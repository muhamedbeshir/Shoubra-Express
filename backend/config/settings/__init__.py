"""
Django settings package
"""
import os
from decouple import config

settings_module = os.environ.get('DJANGO_SETTINGS_MODULE', 'config.settings.dev')
