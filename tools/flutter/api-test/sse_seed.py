"""Create the explicit synthetic SSE integration account."""
from datetime import date
from django.conf import settings
from django.contrib.auth import get_user_model
from core.models import Child
assert settings.DATABASES["default"]["NAME"] == "/tmp/sse.sqlite3"
user = get_user_model().objects.create_superuser("sse-fixture", password="sse-fixture-only")
Child.objects.create(first_name="SSE", last_name="Synthetic", birth_date=date(2026, 1, 1))
