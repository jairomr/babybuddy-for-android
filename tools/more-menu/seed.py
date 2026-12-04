import logging
from datetime import timedelta
from django.contrib.auth import get_user_model
from django.utils import timezone
from core.models import Child, DiaperChange
logging.basicConfig(level=logging.INFO)
user = get_user_model().objects.create_superuser('more-test', '', 'isolated-more-test')
user.settings.language = 'pt-br'
user.settings.save()
child = Child.objects.create(first_name='Menu', last_name='Test', birth_date=timezone.localdate()-timedelta(days=30))
DiaperChange.objects.create(child=child, time=timezone.now(), wet=True, solid=False)
logging.info('Synthetic menu test fixture created')
