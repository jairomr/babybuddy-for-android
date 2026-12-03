"""Synthetic event stream backend; no family data or persistent volume."""
from babybuddy.settings.sandbox import *
DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "/tmp/sse.sqlite3"}}
MEDIA_ROOT = "/tmp/sse-media"
STATICFILES_DIRS = []
ALLOWED_HOSTS = ["babybuddy-sse-backend", "babybuddy-sse-proxy", "localhost", "testserver"]
CSRF_TRUSTED_ORIGINS = ["http://babybuddy-sse-backend:8000", "http://babybuddy-sse-proxy:8000"]
DEBUG = False
