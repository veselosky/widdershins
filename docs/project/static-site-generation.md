# Static Site Generation

  - Theme storage and management
  - Design & build default profile page only theme
  - Content backup and restore (git?)
  - Site build queue?
  - Deploy generated files from private to public storage
  - Post-publish hooks for SSG to trigger ActivityPub Outbox generation

## Content storage and management

Use git as the content database, not SQL.

Implementation:

- Use Dulwich or pygit2 to communicate with repo.
- Require fast-forward commits. Retry if head has moved.
- Create a Django Storage abstraction over the Git Repo.
- Django app maintain a SQLite index of content metadata for fast construction of trees, search, etc.
- Keep a Drafts table in the DB as the "working directory", only save to Git Storage when edits are complete.
- Keep media in separate object storage, not Git. Reference media by ID/URI.
- On `post-receive` hook, add job to build queue.
- At most one build worker per site. (At first, a single worker can do entire installation, all sites. Single-file queue.)
- Git repo contains only site-specific content/data. Themes, templates, and most site configs are system-controlled and injected for builds.
- Successful build trigger deployment.
- Decide strategy for deployment consistency. Atomic full-site deploys? Depth-first rsync?
- Build scheduler should also check deployed SHA against HEAD regularly in case of missed events.

Constraints:

- No Git hosting service. Gitea, GitLab etc. add complexity without adding value. Just speak to git.
- Git is an implementation detail. No repo info is exposed to user or regular Django code; all hidden behind Storage abstraction.