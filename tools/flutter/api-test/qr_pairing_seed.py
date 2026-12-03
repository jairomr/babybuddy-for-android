"""Create synthetic data only in the isolated pairing database."""
from datetime import date
from django.conf import settings
from django.contrib.auth import get_user_model
from core.models import Child
assert settings.DATABASES["default"]["NAME"] == "/tmp/qr-pairing.sqlite3"
user, _ = get_user_model().objects.get_or_create(username="qr-test", defaults={"is_staff": True, "is_superuser": True})
user.set_password("qr-test-only")
user.save()
Child.objects.get_or_create(first_name="QR Test", last_name="Child", defaults={"birth_date": date(2026, 1, 1)})
