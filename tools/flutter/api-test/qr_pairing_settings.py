"""Disposable QR pairing contract server; never use family data."""
from babybuddy.settings.sandbox import *
DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": "/tmp/qr-pairing.sqlite3"}}
MEDIA_ROOT = "/tmp/qr-pairing-media"
STATICFILES_DIRS = []
ALLOWED_HOSTS = ["babybuddy-qr-backend", "localhost", "testserver"]
CSRF_TRUSTED_ORIGINS = ["http://babybuddy-qr-backend:8000"]
DEBUG = False
