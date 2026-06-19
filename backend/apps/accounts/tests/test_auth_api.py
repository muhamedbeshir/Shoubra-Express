"""
Tests for accounts authentication API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from django.utils import timezone
from datetime import timedelta


class TestUserRegistration:
    """Test user registration flow."""

    def test_user_registration_success(self, db, api_client):
        """Register a new user successfully."""
        url = reverse('register')
        data = {
            'email': 'newuser@example.com',
            'phone': '+201001234568',
            'password': 'StrongPass123!',
            'first_name': 'Test',
            'last_name': 'User',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert 'user' in response.data
        assert response.data['user']['email'] == 'newuser@example.com'
        assert response.data['message'] == 'Registration successful. Please verify your phone.'

    def test_user_registration_duplicate_email(self, api_client, customer_user):
        """Register with an existing email should fail."""
        url = reverse('register')
        data = {
            'email': customer_user.email,
            'phone': '+201001234569',
            'password': 'StrongPass123!',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert 'email' in response.data

    def test_user_registration_duplicate_phone(self, api_client, customer_user):
        """Register with an existing phone should fail."""
        url = reverse('register')
        data = {
            'email': 'another@example.com',
            'phone': customer_user.phone,
            'password': 'StrongPass123!',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert 'phone' in response.data

    def test_user_registration_weak_password(self, db, api_client):
        """Register with a weak password should fail."""
        url = reverse('register')
        data = {
            'email': 'weakpass@example.com',
            'phone': '+201001234570',
            'password': '123',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestUserLogin:
    """Test user login flow."""

    def test_user_login_success(self, api_client, customer_user):
        """Login with correct credentials returns tokens."""
        url = reverse('login')
        data = {
            'email': customer_user.email,
            'password': 'testpass123',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'access' in response.data
        assert 'user' in response.data
        assert response.data['user']['email'] == customer_user.email

    def test_user_login_wrong_password(self, api_client, customer_user):
        """Login with wrong password returns 401."""
        url = reverse('login')
        data = {
            'email': customer_user.email,
            'password': 'wrongpassword',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
        assert 'error' in response.data

    def test_user_login_nonexistent_user(self, db, api_client):
        """Login with a non-existent email returns 401."""
        url = reverse('login')
        data = {
            'email': 'nobody@example.com',
            'password': 'testpass123',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_user_login_inactive_user(self, api_client, customer_user):
        """Login with an inactive account returns 401 (authenticate returns None)."""
        customer_user.is_active = False
        customer_user.save()
        url = reverse('login')
        data = {
            'email': customer_user.email,
            'password': 'testpass123',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
        assert 'error' in response.data


class TestUserProfile:
    """Test user profile retrieval and update."""

    def test_user_profile_retrieve(self, auth_client, customer_user):
        """Authenticated user can retrieve own profile."""
        url = reverse('user-profile')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['email'] == customer_user.email

    def test_user_profile_unauthenticated(self, api_client):
        """Unauthenticated user cannot retrieve profile."""
        url = reverse('user-profile')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_user_profile_update(self, auth_client):
        """Authenticated user can update own profile."""
        url = reverse('user-profile')
        data = {'first_name': 'UpdatedName'}
        response = auth_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['first_name'] == 'UpdatedName'


class TestChangePassword:
    """Test password change flow."""

    def test_change_password_success(self, auth_client, customer_user):
        """Change password with correct old password."""
        url = reverse('change-password')
        data = {
            'old_password': 'testpass123',
            'new_password': 'NewStrongPass456!',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

    def test_change_password_wrong_old_password(self, auth_client):
        """Change password with wrong old password should fail."""
        url = reverse('change-password')
        data = {
            'old_password': 'wrongpass',
            'new_password': 'NewStrongPass456!',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert 'error' in response.data


class TestOTP:
    """Test OTP request and verification flow."""

    def test_request_otp(self, auth_client, customer_user):
        """Request OTP for phone verification."""
        url = reverse('request-otp')
        data = {'phone': customer_user.phone}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

    def test_request_otp_wrong_phone(self, auth_client):
        """Request OTP with phone not matching user's phone should fail."""
        url = reverse('request-otp')
        data = {'phone': '+201009999999'}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_verify_otp_success(self, auth_client, customer_user):
        """Verify phone with correct OTP."""
        from apps.accounts.models import OTP
        from apps.accounts.services import generate_otp

        otp = generate_otp(customer_user, OTP.OTPType.PHONE_VERIFICATION, customer_user.phone)
        url = reverse('verify-otp')
        data = {'code': otp.code}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

    def test_verify_otp_invalid_code(self, auth_client):
        """Verify with wrong OTP code should fail."""
        url = reverse('verify-otp')
        data = {'code': '000000'}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_otp_expired(self, auth_client, customer_user):
        """Verify with an expired OTP should fail."""
        from apps.accounts.models import OTP
        from apps.accounts.services import generate_otp
        from django.utils import timezone

        otp = generate_otp(customer_user, OTP.OTPType.PHONE_VERIFICATION, customer_user.phone)
        otp.expires_at = timezone.now() - timedelta(minutes=1)
        otp.save(update_fields=['expires_at'])

        url = reverse('verify-otp')
        data = {'code': otp.code}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
