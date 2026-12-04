#!/usr/bin/env bash
set -euo pipefail
uv run --no-sync python manage.py migrate --noinput
uv run --no-sync python manage.py shell < /fixtures/seed.py
uv run --no-sync python /fixtures/pdf_worker.py &
exec uv run --no-sync python manage.py runserver 0.0.0.0:8000 --noreload
