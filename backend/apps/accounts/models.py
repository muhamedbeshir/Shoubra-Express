"""
Account models - Custom user and OTP
"""
import uuid
from django.db import models
from django.contrib.auth.models import AbstractUser
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel
from core.validators import validate_egyptian_phone

class User(AbstractUser):
    """
    Custom user model for Shoubra Express
    """
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    email = models.EmailField(_('email address'), unique=True)
    phone = models.CharField(_('phone number'), max_length=20, validators=[validate_egyptian_phone])
    
    # User roles
    class Role(models.TextChoices):
        CUSTOMER = 'customer', _('Customer')
        DRIVER = 'driver', _('Driver')
        STORE_EMPLOYEE = 'store_employee', _('Store Employee')
        ADMIN = 'admin', _('Admin')
    
    role = models.CharField(_('role'), max_length=20, choices=Role.choices, default=Role.CUSTOMER)
    is_active = models.BooleanField(_('active'), default=True)
    is_verified = models.BooleanField(_('verified'), default=False)
    
    # Profile fields
    first_name_ar = models.CharField(_('first name (Arabic)'), max_length=100, blank=True)
    last_name_ar = models.CharField(_('last name (Arabic)'), max_length=100, blank=True)
    profile_image = models.ImageField(_('profile image'), upload_to='profiles/', blank=True, null=True)
    
    # Timestamps
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)
    
    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['username', 'phone']
    
    class Meta:
        verbose_name = _('user')
        verbose_name_plural = _('users')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['email']),
            models.Index(fields=['phone']),
            models.Index(fields=['role']),
        ]
    
    def __str__(self):
        return self.email
    
    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}".strip() or self.email
    
    @property
    def full_name_ar(self):
        return f"{self.first_name_ar} {self.last_name_ar}".strip()

class OTP(BaseModel):
    """
    OTP for phone verification
    """
    class OTPType(models.TextChoices):
        PHONE_VERIFICATION = 'phone_verification', _('Phone Verification')
        PASSWORD_RESET = 'password_reset', _('Password Reset')
        LOGIN = 'login', _('Login')
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='otps')
    otp_type = models.CharField(_('OTP type'), max_length=30, choices=OTPType.choices)
    code = models.CharField(_('OTP code'), max_length=6)
    phone = models.CharField(_('phone number'), max_length=20)
    is_used = models.BooleanField(_('used'), default=False)
    expires_at = models.DateTimeField(_('expires at'))
    
    class Meta:
        verbose_name = _('OTP')
        verbose_name_plural = _('OTPs')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user', 'otp_type', 'is_used']),
            models.Index(fields=['expires_at']),
        ]
    
    def __str__(self):
        return f"{self.user.email} - {self.otp_type}"
    
    @property
    def is_expired(self):
        from django.utils import timezone
        return timezone.now() > self.expires_at
