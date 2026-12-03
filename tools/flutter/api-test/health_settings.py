"""Disposable health contract database; never uses the family installation."""
from babybuddy.settings.sandbox import *
DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "/tmp/health.sqlite3"}}
MEDIA_ROOT = "/tmp/health-media"
STATICFILES_DIRS = []
ALLOWED_HOSTS = ["babybuddy-health-api", "localhost", "testserver"]
CSRF_TRUSTED_ORIGINS = ["http://babybuddy-health-api:8000"]
DEBUG = False
