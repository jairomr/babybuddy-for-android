#!/usr/bin/env bash
set -euo pipefail
uv run --no-project python manage.py migrate --noinput
uv run --no-project python manage.py shell < /fixtures/seed.py
uv run --no-project python manage.py process_countdowns &
exec uv run --no-project gunicorn babybuddy.wsgi:application --bind 0.0.0.0:8000 --workers 1 --threads 2 --access-logfile -
