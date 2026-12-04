import os
import time
import logging
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'test_settings')
import django
django.setup()
from reports.models import PDFReport
from reports.pdf.service import generate_report
logging.basicConfig(level=logging.INFO)
while True:
    for report_id in PDFReport.objects.filter(status='queued').values_list('id', flat=True):
        generate_report(report_id)
    time.sleep(2)
