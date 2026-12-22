# syntax=docker/dockerfile:1

FROM ghcr.io/astral-sh/uv:latest AS uv

FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    PATH="/app/.venv/bin:${PATH}"

WORKDIR /app

# Install git and ca-certificates (git is required for git dependencies like fluxer-py)
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=uv /uv /uvx /usr/local/bin/

# Copy dependency definitions first for build caching
COPY pyproject.toml uv.lock* ./

# Install dependencies into virtualenv without copying source yet
RUN uv sync --no-install-project

# Copy application source code
COPY . .

# Finalize project install in the venv
RUN uv sync --frozen || uv sync

# Set up non-root user
RUN groupadd --gid 1000 fishingbucket \
    && useradd \
        --uid 1000 \
        --gid fishingbucket \
        --create-home \
        --no-log-init \
        fishingbucket \
    && chown -R fishingbucket:fishingbucket /app

USER fishingbucket

EXPOSE 5005

CMD ["python", "/app/main.py", "/app/config/config.json"]
