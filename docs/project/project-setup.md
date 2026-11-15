# Project Setup

Define procedures for setting up and running the project, including development, testing, and production environments.

## Docker Local Development and Volume Mapping

- [ ] Docs on bootstrapping an instance with Docker Compose.
- [ ] List volumes needed for persistent data storage.
- [ ] Define volume mappings for persistent data storage in local dev.
- [ ] Allocate Django storages for all volumes, configured from environment.
- [ ] Dockerfile for widdershins application.
- [ ] Configure environment variables for local development.
- [ ] Configure Caddy for local development.
- [ ] Define a Docker Compose configuration for local development.
- [ ] MAYBE Create an interactive script to bootstrap a local dev environment?

### Acceptance Criteria

- [ ] `docker compose -f <file> up` starts without errors.
- [ ] Widdershins application is accessible at `http://localhost:8080`. Health check responds with 200 OK.
- [ ] All persistent data is stored in mapped volumes and is retained across container restarts.
- [ ] Public storages are accessible at their assigned ports or subdomains.
