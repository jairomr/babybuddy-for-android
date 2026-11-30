"""Disposable container only; never mount family data here."""
from babybuddy.settings.sandbox import *

DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "/tmp/notes-test.sqlite3"}}
MEDIA_ROOT = "/tmp/notes-media/files"
STATIC_ROOT = "/tmp/notes-static"
STATICFILES_DIRS = []
ALLOWED_HOSTS = ["babybuddy-mobile-api-test", "localhost", "testserver"]
CSRF_TRUSTED_ORIGINS = ["http://babybuddy-mobile-api-test:8000"]
DEBUG = False
