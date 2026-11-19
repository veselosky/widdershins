# Project Setup

Define procedures for setting up and running the project, including development, testing, and production environments.

## Docker Local Development and Volume Mapping

- [X] List volumes needed for persistent data storage.
  - `default` - Django storage for user-uploaded media files.
  - `staticfiles` - Django storage for static files.
  - `public` - Django storage for public web content.
  - `db` - Database volume for SQLite.
- [X] Define volume mappings for persistent data storage in local dev.
  - default storage -> `var/www/media`
  - staticfiles storage -> `var/www/static`
  - public storage -> `var/www`
  - db volume -> `var/db`
- [ ] Update example.env with storages examples.
- [ ] Django storages settings for all volumes, configured from environment.
- [ ] Dockerfile to build widdershins application (use uv to manage python, trixie-slim as base image).
- [ ] Define a Docker Compose configuration for local development, running the Django application and Caddy. Ensure default, staticfiles, and public volumes are bind-mounted for both Django and Caddy. Code must be bind-mounted to the Django container for development purposes.
- [ ] Create Caddyfile for local development serving content from the mapped volumes on port 8080 and proxying all other requests to Django on port 8000.

### Acceptance Criteria

- [ ] For testing purposes, add a `robots.txt` file to the `public` volume, and a README.md file to the `default` and `staticfiles` volumes.
- [ ] `docker compose -f <file> up` starts without errors.
- [ ] Widdershins application Health check responds with 200 OK at `http://localhost:8000/_check/`.
- [ ] `http://localhost:8080/robots.txt` returns the expected content.
- [ ] `http://localhost:8080/media/README.md` returns the expected content.
- [ ] `http://localhost:8080/static/README.md` returns the expected content.
