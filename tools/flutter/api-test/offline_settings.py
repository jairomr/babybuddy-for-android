"""Private disposable offline synchronization contract backend."""
from babybuddy.settings.sandbox import *

DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "/tmp/offline-contract.sqlite3"}}
MEDIA_ROOT = "/tmp/offline-contract-media"
STATICFILES_DIRS = []
ALLOWED_HOSTS = ["bb-offline-api", "localhost", "testserver"]
CSRF_TRUSTED_ORIGINS = ["http://bb-offline-api:8000"]
DEBUG = False
