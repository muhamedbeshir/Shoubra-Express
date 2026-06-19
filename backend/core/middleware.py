"""
Custom middleware
"""
from django.utils.deprecation import MiddlewareMixin
from apps.settings_app.services import get_platform_setting
import logging

logger = logging.getLogger(__name__)

class StoreModeMiddleware(MiddlewareMixin):
    """
    Injects store mode into request context
    """
    def process_request(self, request):
        try:
            request.store_mode = get_platform_setting().current_mode
        except Exception:
            # Fallback to default if settings not initialized
            from django.conf import settings
            request.store_mode = getattr(settings, 'STORE_MODE', 'single_store')

class AuditLogMiddleware(MiddlewareMixin):
    """
    Logs admin actions for audit trail
    """
    def process_response(self, request, response):
        # Only log mutating operations by authenticated users
        if request.method in ['POST', 'PUT', 'PATCH', 'DELETE']:
            if request.user and request.user.is_authenticated:
                logger.info(
                    f"AUDIT: {request.user.email} performed {request.method} on {request.path}",
                    extra={
                        'user_id': request.user.id,
                        'method': request.method,
                        'path': request.path,
                        'status': response.status_code
                    }
                )
        return response
