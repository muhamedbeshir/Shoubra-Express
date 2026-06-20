"""
SMS Gateway abstraction for sending OTP and notifications
Supports multiple providers: Twilio, Vodafone SMS, etc.
"""
import logging
from django.conf import settings

logger = logging.getLogger(__name__)


class SMSProvider:
    """Base SMS provider interface"""

    def send_sms(self, phone: str, message: str) -> bool:
        raise NotImplementedError


class ConsoleSMSProvider(SMSProvider):
    """Fallback: logs SMS to console"""

    def send_sms(self, phone: str, message: str) -> bool:
        logger.info(f"SMS to {phone}: {message}")
        print(f"[SMS] To: {phone} | Message: {message}")
        return True


class TwilioSMSProvider(SMSProvider):
    """Twilio SMS provider"""

    def __init__(self):
        from twilio.rest import Client
        self.client = Client(
            settings.TWILIO_ACCOUNT_SID,
            settings.TWILIO_AUTH_TOKEN
        )
        self.from_number = settings.TWILIO_FROM_NUMBER

    def send_sms(self, phone: str, message: str) -> bool:
        try:
            self.client.messages.create(
                body=message,
                from_=self.from_number,
                to=phone
            )
            logger.info(f"Twilio SMS sent to {phone}")
            return True
        except Exception as e:
            logger.error(f"Twilio SMS failed: {e}")
            return False


class VodafoneSMSProvider(SMSProvider):
    """Vodafone SMS API provider for Egypt"""

    def send_sms(self, phone: str, message: str) -> bool:
        # TODO: Implement Vodafone SMS API
        # Requires: username, password, sender
        logger.info(f"Vodafone SMS to {phone}: {message}")
        return True


def get_sms_provider() -> SMSProvider:
    """Factory: returns configured SMS provider based on settings"""
    provider_name = getattr(settings, 'SMS_PROVIDER', 'console')

    providers = {
        'console': ConsoleSMSProvider,
        'twilio': TwilioSMSProvider,
        'vodafone': VodafoneSMSProvider,
    }

    provider_class = providers.get(provider_name, ConsoleSMSProvider)
    return provider_class()


def send_otp_sms(phone: str, code: str) -> bool:
    """Send OTP code via SMS"""
    message = f"شبرا إكسبرس: كود التفعيل الخاص بك هو {code}. صالح لمدة 5 دقائق."
    provider = get_sms_provider()
    return provider.send_sms(phone, message)
