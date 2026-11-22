# Widdershins
Counter big tech with your own homestead on the web.

## The vision: A personal home on the social web
> **Every person deserves a home on the web. Content, relationships, and activities belong to people, not platforms.**

You should have a **personal web environment**.

Widdershins is not just another blogging platform, social network, content management system, or personal cloud. It is an integrated environment that combines elements of all four.

The environment provides five core capabilities:

1. **Personal identity:** A persistent identity for participating in the social web.
2. **Personal publishing:** One place for writing, photographs, videos, music, bookmarks, collections, and other content.
3. **Social relationships:** Friends, followers, groups, conversations, and sharing, all on your own site.
4. **Collection and Curation:** A unified interface for following people and websites.
5. **Shared experiences:** Activities people can enjoy together, such as games, collaborative projects, and community events.

### Four architectural principles

**1. Local ownership, global connectivity** -- Each installation owns its users' content and data. Federation provides connectivity without requiring a central service.
**2. Content-type neutrality** -- A photograph, bookmark, blog post, video, and status update are different representations of a common concept: something a person wants to preserve or share. They shouldn't require separate sites, separate accounts, or separate social graphs.
**3. Social interaction without engagement manipulation** -- Chronological feeds, explicit subscriptions, user-controlled filters, and transparent discovery. No algorithmic feed whose primary objective is maximizing time spent on the platform. Spend as much time as you want here. Then go touch grass.
**4. Progressive adoption** -- A personal space should be useful from day one. Features can be enabled individually, as you need them.

## What can I publish?

- A personal website or blog
- Your CV/Resume
- Personal Portfolio
- Social Bookmarks
- Federated Microblog (like Mastodon)
- A public event/appointment calendar (or free/busy calendar)

## What can I follow?

- Fediverse accounts (ActivityPub)
- Websites (RSS)

## Widdershins Owner's Suite

The owner's suite is a Django project that provides tools for building your own personal web environment. It's the "members only" area of Widdershins, where you can manage your own content, relationships, and activities.

### How to use it

After creating your project, set up your development environment:

1. Install [uv](https://docs.astral.sh/uv/):
   ```bash
   # On macOS/Linux:
   curl -LsSf https://astral.sh/uv/install.sh | sh
   # Or with pip:
   pip install uv
   ```

2. Create a virtual environment and install dependencies:
   ```bash
   uv sync
   ```

3. Copy `example.env` to `.env` and configure your environment variables.

4. Run migrations:
   ```bash
   uv run python manage.py migrate
   ```

5. (Optional) Install pre-commit hooks:
   ```bash
   uv run pre-commit install
   ```

## Dependency Management

This project uses [uv](https://docs.astral.sh/uv/) for fast, reliable dependency
management. Dependencies are defined in `pyproject.toml`.

### Adding Dependencies

To add a new dependency:

```bash
uv add <package-name>
```

### Updating Dependencies

To update all dependencies in your environment to their latest compatible versions:

```bash
uv sync --upgrade
```

To update a specific package:

```bash
uv sync --upgrade-package django
```

### Production Deployment

For production, install only the core dependencies:

```bash
uv sync --locked --no-dev
```

See [Local Development](docs/developer/local-dev.md) for Docker development, storage mappings, acceptance checks, and production setup.
