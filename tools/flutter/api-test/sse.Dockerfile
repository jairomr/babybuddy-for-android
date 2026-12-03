FROM ghcr.io/astral-sh/uv:0.9.11-python3.13-bookworm-slim@sha256:b6617231e5b985e887de048bf9100dfb66554d8b3ab07582d852aa59cc932825
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev libpq-dev libpango-1.0-0 libpangoft2-1.0-0 libharfbuzz-subset0 && rm -rf /var/lib/apt/lists/*
WORKDIR /workspace
ENV UV_PROJECT_ENVIRONMENT=/opt/venv UV_PYTHON_DOWNLOADS=never DJANGO_SETTINGS_MODULE=babybuddy.settings.test
