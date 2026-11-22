FROM debian:trixie-slim
COPY --from=ghcr.io/astral-sh/uv:0.13.9 /uv /uvx /bin/
ENV UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_PYTHON=3.14 \
    PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    DATA_DIR=/var
RUN uv python install 3.14
WORKDIR /app
COPY pyproject.toml uv.lock ./
ARG UV_ARGS=--locked --no-dev
RUN uv sync --no-install-project ${UV_ARGS}
COPY . .
RUN uv sync ${UV_ARGS}
EXPOSE 8000
CMD ["granian", "--interface", "wsgi", "--host", "0.0.0.0", "--port", "8000", "widdershins.wsgi:application"]
