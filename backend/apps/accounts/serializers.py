"""
Account serializers
"""
from rest_framework import serializers
from django.contrib.auth.password_validation import validate_password
from .models import User, OTP

class UserSerializer(serializers.ModelSerializer):
    """User serializer"""
    class Meta:
        model = User
        fields = [
            'id', 'email', 'phone', 'role', 'first_name', 'last_name',
            'first_name_ar', 'last_name_ar', 'profile_image', 'is_active',
            'is_verified', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']

class UserRegistrationSerializer(serializers.Serializer):
    """User registration serializer"""
    email = serializers.EmailField()
    phone = serializers.CharField(max_length=20)
    password = serializers.CharField(write_only=True, validators=[validate_password])
    first_name = serializers.CharField(max_length=150, required=False)
    last_name = serializers.CharField(max_length=150, required=False)
    
    def validate_email(self, value):
        if User.objects.filter(email=value).exists():
            raise serializers.ValidationError("User with this email already exists")
        return value
    
    def validate_phone(self, value):
        if User.objects.filter(phone=value).exists():
            raise serializers.ValidationError("User with this phone already exists")
        return value

class OTPRequestSerializer(serializers.Serializer):
    """OTP request serializer"""
    phone = serializers.CharField(max_length=20)

class OTPVerifySerializer(serializers.Serializer):
    """OTP verification serializer"""
    code = serializers.CharField(max_length=6)

class LoginSerializer(serializers.Serializer):
    """Login serializer"""
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True)

class ChangePasswordSerializer(serializers.Serializer):
    """Change password serializer"""
    old_password = serializers.CharField(write_only=True, validators=[validate_password])
    new_password = serializers.CharField(write_only=True, validators=[validate_password])
