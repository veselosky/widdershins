# Running locally

The project targets Python 3.14+ and Django 6.1. Install Docker with the Compose
plugin for container development, or install uv for development on the host.

## Docker development

Seed the acceptance fixtures before starting the stack (these copies overwrite
only the three sample files, so use them with development data):

```bash
mkdir -p var/www/media var/www/static var/db
cp docker/fixtures/robots.txt var/www/robots.txt
cp docker/fixtures/media/README.md var/www/media/README.md
cp docker/fixtures/static/README.md var/www/static/README.md
docker compose -f compose.yaml up --build --wait -d
```

Compose supplies its own development environment; no `.env` file is required.

The UV_ARGS build argument is passed to uv to install dependencies. The `--upgrade` option in the dev environment ensures that the latest versions of dependencies are installed. In production builds, the Dockerfile uses `--locked --no-dev` to install only production dependencies and error if the `uv.lock` file is out of sync with the `pyproject.toml` file.

Django runs migrations and collects static files before starting its development
server with automatic code reload. Caddy starts after Django is healthy.
The project is bind-mounted at `/app`, while Python and the virtual environment
live under `/opt` so host mounts do not hide container dependencies. Rebuild the
image after changing dependencies.

| Storage | Host directory | Django container | Caddy container |
| --- | --- | --- | --- |
| public | `./var/www` | `/var/www` | `/var/www` (read-only) |
| default | `./var/www/media` | `/var/www/media` | `/var/www/media` (read-only) |
| staticfiles | `./var/www/static` | `/var/www/static` | `/var/www/static` (read-only) |
| SQLite | `./var/db` | `/var/db` | Not mounted |

Caddy serves existing public files and the `/media/` and `/static/` paths directly.
Other requests go to Django on port 8000. Both published ports are restricted to
localhost. Persistent data is ignored by Git and survives container recreation.
Public storage is served from the web root, including media and static subdirectories;
keep private files outside this tree.

Check the acceptance URLs:

```bash
curl --fail http://localhost:8000/_check/
curl --fail http://localhost:8080/robots.txt
curl --fail http://localhost:8080/media/README.md
curl --fail http://localhost:8080/static/README.md
curl --fail http://localhost:8080/_check/
```

Expected responses are 200 OK. The health endpoint has an empty body; the file
bodies match their files in `docker/fixtures/`. The final request checks proxying.
The sample robots file disallows all crawlers. Stop with `docker compose down`;
inspect startup problems with `docker compose logs`.

## Host development and testing

```bash
uv sync --locked
cp example.env .env
pre-commit install
uv run python manage.py migrate
uv run python manage.py runserver
uv run tox run
```

The default storage paths are the same `var` directories used by Compose. Stop
Compose before using the same ports on the host. `example.env` documents backend,
JSON options, root, URL, and database overrides. The `public` storage is available
through `django.core.files.storage.storages["public"]`. It is served by Caddy;
Django's development server does not serve the public root.

## Production

Build with `docker build -t widdershins .`. The image uses Debian trixie-slim,
uv-managed Python 3.14, locked runtime dependencies, and Granian on port 8000.
The development Compose configuration is intended for local use. For production,
run this image without a source bind mount or development server, provide a
secret `SECRET_KEY`, `ALLOWED_HOSTS`, `DEBUG=False`, and an explicit `RELEASE_ID`.
Set `DATA_DIR` to a persistent writable mount, or configure external storage via
the backend and JSON options in `example.env`. Back up SQLite and media/public
content; static files can be regenerated.

Using the same environment and persistent mounts, run `python manage.py migrate
--noinput` and `python manage.py collectstatic --noinput` as deployment steps before
starting Granian. Put a TLS reverse proxy in front of it, serve the storage paths
through the web server or object storage, and set `USE_TLS=True` when the trusted
proxy sets `X-Forwarded-Proto`. Do not expose Granian directly to the internet.

The container layout follows the [uv Docker guide](https://docs.astral.sh/uv/guides/integration/docker/);
Caddy routing uses mutually exclusive [handle blocks](https://caddyserver.com/docs/caddyfile/directives/handle).
