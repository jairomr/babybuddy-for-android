"""Start an isolated API contract fixture with no production volumes or ports."""
import os
import runpy
import subprocess
import sys
import django
from django.core.management import call_command

django.setup()
call_command("migrate", interactive=False)
runpy.run_path("/fixtures/seed.py")
subprocess.Popen([sys.executable, "manage.py", "process_countdowns"])
os.execv(sys.executable, [sys.executable, "-m", "gunicorn", "babybuddy.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "1", "--threads", "2", "--access-logfile", "-"])
