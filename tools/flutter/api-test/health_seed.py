"""Synthetic users/children only, executed in the disposable Docker database."""
import logging
from datetime import date
from django.contrib.auth import get_user_model
from core.models import Child
from core.incident_models import IncidentType

logger = logging.getLogger('health.fixture')
user = get_user_model().objects.create_superuser('health-test', 'health@example.invalid', 'health-test-only')
user.settings.pagination_count = 2
user.settings.language = 'pt-br'
user.settings.weight_unit = 'lb'
user.settings.save()
Child.objects.create(first_name='Synthetic', last_name='Health', birth_date=date(2026, 6, 1))
Child.objects.create(first_name='Other', last_name='Child', birth_date=date(2026, 8, 1))
IncidentType.objects.get_or_create(name='Synthetic reflux')
logger.info('health_fixture_ready')
