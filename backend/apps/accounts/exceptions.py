"""
Account exceptions
"""
from core.exceptions import ServiceValidationError

class InvalidOTPError(ServiceValidationError):
    """Raised when OTP is invalid"""
    def __init__(self, message="Invalid or expired OTP"):
        super().__init__(message, code='invalid_otp')

class PhoneAlreadyVerifiedError(ServiceValidationError):
    """Raised when phone is already verified"""
    def __init__(self, message="Phone already verified"):
        super().__init__(message, code='phone_already_verified')

class UserNotActiveError(ServiceValidationError):
    """Raised when user account is not active"""
    def __init__(self, message="User account is not active"):
        super().__init__(message, code='user_not_active')
