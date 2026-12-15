# Web Metadata and Content Model

Widdershins is explicitly web-focused, and its metadata and content model are designed to fit web use cases: accessible presentation for humans, search engine optimization, social media integration, and optimized views for AI crawlers and other robots. 

Since Widdershins operates with Hugo at the center of its publishing workflow, it's metadata model must be compatible with Hugo's [front matter](https://gohugo.io/content-management/front-matter/) model and expressable in YAML (preferred), TOML, or JSON.

The core metadata model derives primarily from two sources: Hugo's [front matter](https://gohugo.io/content-management/front-matter/) model and the [Schema.org CreativeWork](https://schema.org/CreativeWork) vocabulary. The model is designed to be extensible, supporting additional content types derived from CreativeWork, and additional metadata as needed for specific use cases.

The model is informed by the following standards, all of which are used by the system in some way:

- The [HTML Living Standard](https://html.spec.whatwg.org/multipage/)
- [Schema.org](https://schema.org/)
- [Open Graph](https://ogp.me/)
- [Twitter Cards](https://developer.twitter.com/en/docs/twitter-for-websites/cards/overview/abouts-cards)
- [RSS](https://www.rssboard.org/rss-specification)
- [Atom](https://tools.ietf.org/html/rfc4287)
- [ActivityPub](https://www.w3.org/TR/activitypub/)
- [Activity Streams 2.0](https://www.w3.org/TR/activitystreams-core/)
- [Activity Streams Vocabulary](https://www.w3.org/TR/activitystreams-vocabulary/)
- [Web Content Accessibility Guidelines (WCAG)](https://www.w3.org/WAI/standards-guidelines/wcag/)
- More generally, compatibility with the [IndieWeb](https://indieweb.org/) and [Fediverse](https://fediverse.party/) communities.

