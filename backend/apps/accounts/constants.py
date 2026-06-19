"""
Account constants
"""
from django.utils.translation import gettext_lazy as _

OTP_LENGTH = 6
OTP_EXPIRY_MINUTES = 5

PASSWORD_MIN_LENGTH = 8
PASSWORD_MAX_LENGTH = 128

USER_ROLES = {
    'customer': _('Customer'),
    'driver': _('Driver'),
    'store_employee': _('Store Employee'),
    'admin': _('Admin'),
}
