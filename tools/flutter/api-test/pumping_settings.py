"""Disposable expression contract database; no family volumes or credentials."""
from babybuddy.settings.sandbox import *

DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "/tmp/expression-contract.sqlite3"}}
MEDIA_ROOT = "/tmp/expression-contract-media"
STATICFILES_DIRS = []
ALLOWED_HOSTS = ["bb-expression-api", "localhost", "testserver"]
CSRF_TRUSTED_ORIGINS = ["http://bb-expression-api:8000"]
DEBUG = False
