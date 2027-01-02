# Architecture Overview

Widdershins is architected as a system, not just an application. It manages a user's personal space on the web, and allows the user to participate in the social web using open federation protocols like ActivityPub.

The system consists of multiple processes and storage areas. All the web serving processes can and should be fronted by a CDN to improve performance and scalability. The system is designed to scale down to a single user on a single (and not very powerful) server, and scale up to thousands of users across multiple servers.

## Principles

- Enable POSSE: Publish (on your) Own Site, Syndicate Elsewhere
- Widdershins manages the website and its content. Federation protocols are interchangeable interfaces through which that content participates in the wider social web.
- Content resources are file-based and canonical. Databases maintain indexes, operational state, relationships, and other structured information useful to the application.
- Representations are secondary. They are generated from resources, and cached or stored for performance. A resource may have any number of representations in different formats.
- Activities are first-class objects.
- Persona: A public-facing identity that participates in the social web.
- Site: A personal web space with a dedicated git repository for its resources. A site IS A persona, but additional personas may be associated with a site (e.g. a family website is a persona representing the family, but each family member may also have a persona on that site).
- User: An authenticated account that operates the software. Users have a many-to-many relationship with sites. A user may operate multiple sites, and a site may be operated by multiple users. Users may have different roles and permissions on each site. One user is the designated owner of a site, and has full administrative permissions on that site. Users are only related to personas through sites, not directly, although permissions may restrict which personas on a site a given user has access to, or whether they have permission to create new personas.

## Constraints and Non-Goals

Widdershins' philosophy is to allow participation in the public social web. It is therefore geared around publishing public and semi-public[^1] content. We believe this is the wrong platform for private communication (even if that feature is supported by underlying protocols like ActivityPub).

[^1]: We define semi-public content as *unlisted* but *ungated*. Anyone with the URL has access.

**Facilitating private conversation is a non-goal of Widdershins.** We encourage users to use Signal, encrypted email, or some other dedicated app that supports end to end encryption for private communications.

Gated content and/or targeted syndication (syndication explicitly addressed only to specific participants) is not supported currently. Such features may be supported in the future through integration with other apps.

Additional constraints:

- A website is an exportable artifact useful independent of Widdershins. A published website should remain functional even if the application that manages it is unavailable. This is why the system is focused on static asset generation and caching, rather than dynamic content generation.
- Canonical content should be usable without a running Widdershins instance (that is, the site generator can do its work when the CMS is down).
- Moving a website between Widdershins instances should be a supported operation.
- Discontinuing participation in a federation protocol should not affect the underlying website.
- Publication exposes a coherent version of the generated website. A failed build leaves the previous version available. 
- Activities that reference content *must* be published *after* the content's publication, not before. Outbound federation does not announce an unpublished version (it is downstream of publication).
- Third-party content is *untrusted* and must always be carefully controlled and sanitized wherever it is used.

## Data Stores

There are many data stores in a Widdershins system. Each store has a specific purpose, and is optimized for that purpose. The stores are designed to be independent of each other, so that they can be scaled independently. The data stores described in this document are called out explicitly because they are used for inter-process communcation within the system. Each logical application may have one or more data stores used internally, but those stores are not described here.

1. The Management Database -- Stores structured data used to manage the application itself: user accounts and permissions, configuration settings, associating sites with users. This database holds the orchestration information that manages the Widdershins system as a whole.
2. The Content Repository -- Stores canonical text-based content for each site as a git repository. Each site has a separate, dedicated repository. Also contains Hugo configuration for the static site generator, and metadata about uploaded media files. The content repository is the canonical source of truth for all content on the site, including configuration and metadata needed to build the site. (Hugo themes are stored separately and referenced by the site configuration, so they are not part of the content repository.)
3. Uploaded Media Storage -- Stores media files uploaded by users. Media here means any binary files or documents that cannot easily be versioned in git, including images, audio, video, PDF.
4. The Social Database -- Stores the social graph and *durable* data from social interactions: followers, following, likes, replies, webmentions. Includes any data or content that originates elsewhere, but may be used when generating the site.
5. The Social Cache -- Stores copies of third-party content that will be presented to the user in the Social Dashboard or used as part of the public social data. This content is ephemeral and unversioned. It could (theoretically) be regenerated at any time by re-fetching it from the original source, but caching it improves performance and reduces load on third-party servers.
6. The Public Site -- Stores the static files generated by the static site generator for serving to the public web. This content is representational, not canonical. It is generated from the canonical content in the content repository and may be regenerated at any time.
7. The Public Media Storage -- Stores media files that are part of the public site, such as images, audio, and video. These files are typically a rendition of uploaded media reformatted for public consumption, such as resized images or transcoded video.
8. Public Social Data -- Stores the output of the social pipeline, where it can be referenced by the public site.

## Logical Applications

The system can be divided into logical domains of work. Each of those domains has a logical application to manage it. Applications are shown in this document as single entities for simplicity, but they may be implemented as multiple processes including web listeners and background workers, and may use one or more data stores internally to accomplish their tasks. Such details are not described here, but are covered in the implementation documentation for each application.

The logical applications are:

1. The Owner's Suite -- This is the authenticated area of the application. Orchestration of the overall system is handled here. It provides UI for configuring other applications in the system. It contains tools for managing the instance itself. It includes two major sub-components:
   1. Content Management System -- Where users administer their personal web space, create and edit content, and manage their digital identity.
   2. Social Dashboard -- Where users interact with the social web and consume third-party content.
2. The Inbox -- The inbox is the ingestion engine for receiving content and activities from other users and services. Where polling is used, the inbox is responsible for fetching content from third-party services.
3. The Static Site Generator -- A static site generator transforms canonical content into static files in multiple formats for serving to the public web.
4. The Media Pipeline -- The media pipeline transforms uploaded media into renditions suitable for public consumption, such as resizing images or transcoding video.
5. The Social Pipeline -- The social pipeline transforms social data into a format suitable for public consumption, such as generating ActivityPub JSON for likes and replies for content objects.
6. Fedimail -- Fedimail handles all outbound content delivery, including webmentions, ActivityPub Federation, and any push-style syndication. 
7. The Web Server -- The web server serves static files to the public web.

These applications communicate largely through shared data stores. They are designed to be independent and severable. While one service may be down, others could continue to operate. They may have different availability requirements, and may be scaled independently. For example, the social pipeline may be scaled up to handle a large number of incoming social interactions, while the static site generator may only need to run occasionally when content is updated.

## Data flow: Apps and data stores

```mermaid
flowchart TD
    subgraph inputlayer ["Input Layer"]
      direction LR
      subgraph ownersuite ["Owner's Suite"]
        direction LR
        CMS ~~~ socialdash["Social dashboard"]
      end
      subgraph publicapi ["Public API"]
        inbound(["ActvityPub<br>Webmention<br>RSS Subs"]) --> inbox[Inbox]
      end
    end
    subgraph privatedata ["Private data store"]
      direction TD
      subgraph contentrepo ["Content repository"]
        direction LR
        mediauploads[(Media uploads)] ~~~ gitrepo[(Git repos)]
      end
      subgraph socialdata ["Social data"]
        direction LR
        socialdb[(Social DB)] ~~~ socialcache[(Social Cache)]
      end
      subgraph managementdata ["Management data"]
        direction LR
        mgmtdb[(Management DB)]
      end
      contentrepo ~~~ managementdata
    end
    inputlayer --> privatedata
    subgraph publishing ["Publishing"]
      direction LR
      pipeline[Media Pipeline] ~~~ sitegen[Site Generator]
      sitegen[Site Generator] ~~~ socialpipe[Social Pipeline]
    end
    privatedata --> publishing
    subgraph public ["Public data"]
      direction LR
      publicsite[(Public Site)] ~~~ publicmedia[(Public Media)]
      publicmedia ~~~ activitylog[(Activity Log)]
      activitylog ~~~ socialmeta[(Social Data)]
    end
    publishing --> public
    subgraph delivery ["Delivery Layer"]
      direction LR
      fedimail[Federation/Syndication] ~~~ caddy[Caddy Public Web Server]
    end
    public --> delivery
```

## Data Flow: Pace Layers and Publishing Lanes

To achieve efficient and scalable publishing, the system is divided into three publishing lanes based on the pace of change and dependency chain. The lanes may reference each other's objects, but they operate independently. Because cross-lane dependencies are by reference, a change in one lane does not necessarily require a change in other lanes.

Publishing lanes execute independently, but publication may be coordinated across lanes when resource availability or consistency requires it (e.g. when a page references a specific rendition of a media file, the pipeline must complete the rendering before the page is published).

Rationale for the lanes is:
- Different transformation costs.
- Different dependency structures.
- Different publication granularity.
- Different consistency and latency requirements.

"Pace" is a consequence of these differences, rather than the primary architectural constraint.

### Media Lane (slowest pace)
```mermaid
flowchart TD
  CMS[Content Management System] -->|Files| mediauploads[(Media Uploads)]
  CMS -->|Metadata| gitrepo[(Git Repo)]
  CMS -->|Index| mgmtdb[(Management DB)]
  mediauploads -->|Files| pipeline[Media Pipeline]
  gitrepo -->|Config| pipeline[Media Pipeline]
  mgmtdb -->|Index| pipeline[Media Pipeline]
  pipeline[Media Pipeline] --> publicmedia[(Public Media)]
```
Media files are typically created and edited outside the CMS, uploaded, stored as-is, and never changed. Renditions are created as configured and also rarely changed. Public media files are "unlisted", that is, not discoverable except by reference from the public site.

Metadata about media files is stored and versioned in the content repository so the static site generator is aware of it. The management database indexes the metadata for CMS use. Configuration settings for the media pipeline are derived from the site configuration in the content repository (the theme configuration specifies the types of renditions required by the theme).

The media pipeline uses the index from the management database to determine when media is no longer referenced by any content, and may delete unreferenced media files (if configured to do so).

### Content Lane (medium pace)
```mermaid
flowchart TD
  CMS[Content Management System] -->|Content, Config| gitrepo[(Git Repos)]
  CMS -->|Index| mgmtdb[(Management DB)]
  gitrepo -->|Content, Config| sitegen[Site Generator]
  sitegen[Site Generator] --> publicsite[(Public Site)]
  sitegen --> activitylog[(Activity Log)]
```

Content is created and edited in the CMS, stored in the content repository, and published to the public site. The management database indexes the content for CMS use. Configuration settings for the static site generator are stored in the content repository, allowing site regeneration to occur even when the CMS is unavailable. 

- Resources have stable internal identities.
- Resource identity is independent of repository layout.
- Public identifiers remain stable across edits and reorganizations.
- Representations can move or be regenerated without changing resource identity.
- Infrastructure placement is independent of public identity.
- Domain changes and migrations are explicitly recognized as identity lifecycle events.

A publishing event in the content lane typically involves synchronized update of many files: an article, section page, home page, category page, RSS feed, sitemap, and search index may all need updating from one event. For this reason, the site is generated and published as a single artifact. (But for efficiency, the site generator may shortcut to regenerate only defined subsets, pulling the rest from previous generations, when it is safe to do so.)

After generating the public site, the site generator calculates the diff from the previous publication and updates the Activity Log, a log of events related to content activity. For example, an article in the repository may be scheduled for future publication. At publication time, the site generator regenerates the site to make the article available, and at that time adds a Create Activity to the Activity Log. If the Article contains outgoing webmentions, those too are added to the Activity Log.

Although Hugo has some media processing capabilities, we do not use them. Media is included in the site by reference only. Hugo sees media as URLs, not files. This helps keep site generation fast and efficient.

### Social Lane (fastest pace)
```mermaid
flowchart TD
  inbox[Inbox] --> socialdb[(Social DB)]
  dashboard[Social Dashboard] --> socialdb[(Social DB)]
  inbox[Inbox] --> socialcache[(Social Cache)]
  dashboard --> socialcache[(Social Cache)]
  activitylog[(Activity Log)] --> socialpipe[Social Pipeline]
  socialdb --> socialpipe[Social Pipeline]
  socialcache --> socialpipe[Social Pipeline]
  socialpipe[Social Pipeline] --> publicsite[(Public Social Data)]
  publicsite --> fedimail[Federation/Syndication]
```

Social data's pace of change is unpredictable and potentially rapid, since much of it comes from third parties. Social data often references a specific content object; changes do not require index updates or site regeneration. Therefore, social data is published independently of content and media, and included in the public site by reference only (typically using client-side JavaScript). This prevents unnecessary regeneration of files that have not changed, and allows social data to be updated in near real-time.

The Social Pipeline is responsible for creating many of the static files used in social web interactions, such as the ActivityPub `outbox`, `followers`, and `following` files, as well as ActivityPub `replies` and `likes` files for content. It reads from the Activity Log to discover content Activities, and the Social Database to discover other social activities. The files it generates may use content from the Social Cache, such as avatar images.

Social data is an enhancement to the published website rather than a dependency required for it to function. A public article should remain readable, navigable, and accessible even if the Social Pipeline is unavailable or JavaScript is disabled.

As with the site itself, social data is published as static files and remains available even if the pipeline is down.

The Federation/Syndication app (Fedimail for short) monitors the Social Data for new Activities, changes in followers, and other syndicatable events, and delivers outbound messages for those events (including webmentions).

## Fault Isolation

The high variability of remote traffic and media processing should not be allowed to compromise the availability of public content or routine CMS operations.

| Failure | Expected architectural behavior |
|---|---|
| CMS unavailable | Previously published websites remain available |
| Site build fails | Previous published version remains available |
| Media processing backlog | Existing content remains available |
| Remote federation server unavailable | Local publishing continues |
| Fedimail unavailable | Distribution requests are retained |
| Social Cache lost | Social Dashboard functionality may be temporarily degraded |
| Social Pipeline unavailable | Website content remains available with potentially stale social data |
| Inbox overloaded | Public content serving remains substantially unaffected |
