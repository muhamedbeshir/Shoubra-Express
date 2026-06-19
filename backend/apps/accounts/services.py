"""
Account services - Business logic
"""
import random
import string
from datetime import timedelta
from django.utils import timezone
from django.conf import settings
from .models import User, OTP
from .constants import OTP_LENGTH, OTP_EXPIRY_MINUTES
from .exceptions import InvalidOTPError, PhoneAlreadyVerifiedError, UserNotActiveError

def generate_otp(user: User, otp_type: str, phone: str) -> OTP:
    """Generate OTP for user"""
    # Invalidate any existing OTPs
    OTP.objects.filter(user=user, otp_type=otp_type, is_used=False).update(is_used=True)
    
    # Generate new OTP
    code = ''.join(random.choices(string.digits, k=OTP_LENGTH))
    expires_at = timezone.now() + timedelta(minutes=OTP_EXPIRY_MINUTES)
    
    otp = OTP.objects.create(
        user=user,
        otp_type=otp_type,
        code=code,
        phone=phone,
        expires_at=expires_at
    )
    
    # TODO: Send OTP via SMS provider
    # For now, log it
    print(f"OTP for {user.email}: {code}")
    
    return otp

def verify_otp(user: User, otp_type: str, code: str) -> bool:
    """Verify OTP code"""
    try:
        otp = OTP.objects.get(
            user=user,
            otp_type=otp_type,
            code=code,
            is_used=False
        )
    except OTP.DoesNotExist:
        raise InvalidOTPError()
    
    if otp.is_expired:
        raise InvalidOTPError("OTP has expired")
    
    # Mark as used
    otp.is_used = True
    otp.save(update_fields=['is_used'])
    
    return True

def create_user(email: str, phone: str, password: str, role: str = User.Role.CUSTOMER, **extra_fields) -> User:
    """Create a new user"""
    user = User.objects.create_user(
        username=email,
        email=email,
        phone=phone,
        password=password,
        role=role,
        **extra_fields
    )
    return user

def activate_user(user: User) -> User:
    """Activate user account"""
    user.is_active = True
    user.is_verified = True
    user.save(update_fields=['is_active', 'is_verified'])
    return user

def deactivate_user(user: User) -> User:
    """Deactivate user account"""
    if not user.is_active:
        raise UserNotActiveError()
    user.is_active = False
    user.save(update_fields=['is_active'])
    return user

def verify_phone(user: User, code: str) -> User:
    """Verify user's phone number"""
    if user.is_verified:
        raise PhoneAlreadyVerifiedError()
    
    verify_otp(user, OTP.OTPType.PHONE_VERIFICATION, code)
    user.is_verified = True
    user.save(update_fields=['is_verified'])
    return user
