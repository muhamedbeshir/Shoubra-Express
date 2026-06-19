"""
Custom exception handling
"""
from rest_framework.views import exception_handler
from rest_framework.response import Response
from rest_framework import status
from django.core.exceptions import ValidationError as DjangoValidationError
import logging

logger = logging.getLogger(__name__)

def custom_exception_handler(exc, context):
    """
    Custom exception handler that provides consistent error responses
    """
    # Call REST framework's default exception handler first
    response = exception_handler(exc, context)
    
    # Handle Django ValidationError
    if isinstance(exc, DjangoValidationError):
        return Response(
            {'detail': exc.messages if hasattr(exc, 'messages') else str(exc)},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Custom handling for other exceptions
    if response is not None:
        # Add error code for better client handling
        response.data['status_code'] = response.status_code
        
        # Log server errors
        if response.status_code >= 500:
            logger.error(f"Server error: {exc}", exc_info=True)
    
    return response

class ServiceValidationError(Exception):
    """Base exception for service layer validation errors"""
    def __init__(self, message, code=None):
        self.message = message
        self.code = code or 'validation_error'
        super().__init__(self.message)

class InsufficientFundsError(ServiceValidationError):
    """Raised when user has insufficient funds"""
    def __init__(self, message="Insufficient funds"):
        super().__init__(message, code='insufficient_funds')

class StockUnavailableError(ServiceValidationError):
    """Raised when requested stock is unavailable"""
    def __init__(self, message="Stock unavailable"):
        super().__init__(message, code='stock_unavailable')

class InvalidCouponError(ServiceValidationError):
    """Raised when coupon is invalid"""
    def __init__(self, message="Invalid coupon"):
        super().__init__(message, code='invalid_coupon')

class OrderStatusError(ServiceValidationError):
    """Raised when order status transition is invalid"""
    def __init__(self, message="Invalid order status transition"):
        super().__init__(message, code='invalid_status_transition')
