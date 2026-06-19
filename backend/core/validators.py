"""
Validators
"""
import phonenumbers
from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _

def validate_egyptian_phone(value):
    """Validate Egyptian phone number"""
    try:
        parsed = phonenumbers.parse(value, 'EG')
        if not phonenumbers.is_valid_number(parsed):
            raise ValidationError(_('Invalid Egyptian phone number'))
    except phonenumbers.NumberParseException:
        raise ValidationError(_('Invalid phone number format'))

def validate_positive(value):
    """Validate that value is positive"""
    if value <= 0:
        raise ValidationError(_('Value must be positive'))
