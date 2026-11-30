from datetime import timedelta
from django.contrib.auth import get_user_model
from django.utils import timezone
from core.models import Child
from careplans.models import MedicationTreatment

# Isolated, disposable database only. These credentials are synthetic fixtures.
get_user_model().objects.create_superuser('mobile-test', 'mobile@example.invalid', 'mobile-test-only')
child = Child.objects.create(first_name='Test', last_name='Child', birth_date='2026-01-01')
Child.objects.create(first_name='Other', last_name='Child', birth_date='2026-02-01')
MedicationTreatment.objects.create(child=child, name='Synthetic treatment', dosage='1', dosage_unit='drops',
    start=timezone.now()-timedelta(minutes=5), interval_minutes=60, time_zone='UTC')

from django.contrib.auth.models import Permission
viewer = get_user_model().objects.create_user('mobile-viewer', password='mobile-viewer-only')
viewer.user_permissions.add(*Permission.objects.filter(codename__in=[
    'view_child', 'view_countdownactivity', 'view_countdownpreset']))
