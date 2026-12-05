"""Synthetic fixture for size planning and optional rash HTTP contracts."""

import runpy
from datetime import timedelta
from django.contrib.auth import get_user_model
from django.utils import timezone
from core.models import Child, Weight
from core.diaper_inventory_services import configure, adjust

runpy.run_path("/fixtures/seed.py")
user = get_user_model().objects.get(username="mobile-test")
child = Child.objects.get(first_name="Test", last_name="Child")
today = timezone.localdate()
Weight.objects.create(
    child=child, date=today - timedelta(days=8), weight=3200, unit="g"
)
Weight.objects.create(child=child, date=today - timedelta(days=2), weight=3.45, unit="kg")
configure(user, child.pk, "size_03", 3)
adjust(user, child.pk, "size_03", 30, "add")
