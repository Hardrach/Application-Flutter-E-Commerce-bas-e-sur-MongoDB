"""
WSGI config for ecommerce project.

This module contains the WSGI application used by Django's development server
and any production WSGI deployments.
"""

import os
import sys
from django.core.wsgi import get_wsgi_application

# Add the project directory to Python path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# Set the Django settings module
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'ecommerce.settings')

# This application object is used by any WSGI server configured to use this file.
application = get_wsgi_application()