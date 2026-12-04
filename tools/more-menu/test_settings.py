from babybuddy.settings.sandbox import *
DATABASES = {'default': {'ENGINE': 'django.db.backends.sqlite3', 'NAME': '/tmp/more-menu.sqlite3'}}
MEDIA_ROOT = '/tmp/more-menu-media'
ALLOWED_HOSTS = ['more-menu-api', 'localhost', 'testserver']
CSRF_TRUSTED_ORIGINS = ['http://more-menu-api:8000']
STATICFILES_DIRS = []
CELERY_ENABLED = True
BABY_BUDDY = {**BABY_BUDDY, 'ALLOW_UPLOADS': True}
