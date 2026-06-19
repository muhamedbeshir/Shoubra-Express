"""
Account selectors - Read-side queries
"""
from django.db.models import Q
from .models import User, OTP

def get_user_by_email(email: str) -> User:
    """Get user by email"""
    return User.objects.get(email=email)

def get_user_by_phone(phone: str) -> User:
    """Get user by phone"""
    return User.objects.get(phone=phone)

def get_user_by_id(user_id: str) -> User:
    """Get user by ID"""
    return User.objects.get(id=user_id)

def list_users(role: str = None, is_active: bool = None, search: str = None):
    """List users with filters"""
    queryset = User.objects.all()
    
    if role:
        queryset = queryset.filter(role=role)
    
    if is_active is not None:
        queryset = queryset.filter(is_active=is_active)
    
    if search:
        queryset = queryset.filter(
            Q(email__icontains=search) |
            Q(phone__icontains=search) |
            Q(first_name__icontains=search) |
            Q(last_name__icontains=search)
        )
    
    return queryset

def get_latest_otp(user: User, otp_type: str) -> OTP:
    """Get latest OTP for user"""
    return OTP.objects.filter(
        user=user,
        otp_type=otp_type,
        is_used=False
    ).order_by('-created_at').first()
