FROM node:24-bookworm-slim AS node
FROM ghcr.io/astral-sh/uv:0.9.11 AS uv
FROM python:3.13-bookworm
COPY --from=uv /uv /usr/local/bin/uv
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
WORKDIR /workspace
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
