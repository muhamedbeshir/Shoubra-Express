"""
Tests for accounts User model.
"""
import pytest
from django.contrib.auth import get_user_model
from django.db import IntegrityError

User = get_user_model()


class TestUserModel:
    """Test User model creation and methods."""

    def test_create_user(self, db):
        """Create a regular user successfully."""
        user = User.objects.create_user(
            username='testuser@example.com',
            email='testuser@example.com',
            phone='+201001234567',
            password='testpass123',
        )
        assert user.email == 'testuser@example.com'
        assert user.phone == '+201001234567'
        assert user.is_active is True
        assert user.is_staff is False
        assert user.is_superuser is False
        assert user.role == User.Role.CUSTOMER
        assert user.check_password('testpass123')

    def test_create_superuser(self, db):
        """Create a superuser successfully."""
        admin = User.objects.create_superuser(
            username='admin@example.com',
            email='admin@example.com',
            phone='+201009876543',
            password='adminpass123',
        )
        assert admin.is_staff is True
        assert admin.is_superuser is True

    def test_user_str(self, db):
        """String representation returns email."""
        user = User.objects.create_user(
            username='strtest@example.com',
            email='strtest@example.com',
            phone='+201001234568',
            password='testpass123',
        )
        assert str(user) == user.email

    def test_user_deactivate(self, db):
        """User can be deactivated (set is_active=False)."""
        user = User.objects.create_user(
            username='deactivate@example.com',
            email='deactivate@example.com',
            phone='+201001234569',
            password='testpass123',
        )
        assert user.is_active is True
        user.is_active = False
        user.save()
        user.refresh_from_db()
        assert user.is_active is False

    def test_user_full_name(self, db):
        """Full name property works correctly."""
        user = User.objects.create_user(
            username='fullname@example.com',
            email='fullname@example.com',
            phone='+201001234570',
            password='testpass123',
            first_name='Ahmed',
            last_name='Ali',
        )
        assert user.full_name == 'Ahmed Ali'

    def test_user_full_name_fallback_to_email(self, db):
        """Full name falls back to email when no name set."""
        user = User.objects.create_user(
            username='noname@example.com',
            email='noname@example.com',
            phone='+201001234571',
            password='testpass123',
        )
        assert user.full_name == user.email

    def test_user_unique_email(self, db):
        """Duplicate email raises IntegrityError."""
        User.objects.create_user(
            username='dup@example.com',
            email='dup@example.com',
            phone='+201001234572',
            password='testpass123',
        )
        with pytest.raises(IntegrityError):
            User.objects.create_user(
                username='dup2@example.com',
                email='dup@example.com',
                phone='+201001234573',
                password='testpass123',
            )

    def test_user_roles(self, db):
        """User role field works correctly."""
        user = User.objects.create_user(
            username='role@example.com',
            email='role@example.com',
            phone='+201001234574',
            password='testpass123',
            role=User.Role.DRIVER,
        )
        assert user.role == User.Role.DRIVER
        user.role = User.Role.STORE_EMPLOYEE
        user.save()
        user.refresh_from_db()
        assert user.role == User.Role.STORE_EMPLOYEE
