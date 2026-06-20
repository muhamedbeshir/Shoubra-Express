"""
Firebase Cloud Messaging integration for push notifications
"""
import logging
from typing import Optional
from django.conf import settings
from firebase_admin import credentials, initialize_app, messaging
from firebase_admin.exceptions import FirebaseError

logger = logging.getLogger(__name__)

_firebase_app = None


def initialize_fcm():
    """Initialize Firebase app with service account credentials"""
    global _firebase_app
    try:
        cred_path = getattr(settings, 'FCM_CREDENTIALS_PATH', None)
        if cred_path:
            cred = credentials.Certificate(cred_path)
            _firebase_app = initialize_app(cred)
            logger.info("Firebase initialized successfully")
        else:
            logger.warning("FCM_CREDENTIALS_PATH not set, FCM disabled")
    except Exception as e:
        logger.error(f"Failed to initialize Firebase: {e}")


def send_push_message(
    fcm_token: str,
    title: str,
    body: str,
    data: Optional[dict] = None,
    badge: Optional[int] = None,
    sound: str = "default",
) -> bool:
    """Send a push notification to a single device via FCM"""
    if not _firebase_app:
        logger.warning("Firebase not initialized, skipping push")
        return False

    try:
        message = messaging.Message(
            notification=messaging.Notification(
                title=title,
                body=body,
            ),
            data={k: str(v) for k, v in (data or {}).items()},
            token=fcm_token,
            android=messaging.AndroidConfig(
                priority='high',
                notification=messaging.AndroidNotification(
                    sound=sound,
                    default_sound=True,
                    channel_id='shoubra_orders',
                    priority='high',
                ),
            ),
            apns=messaging.APNSConfig(
                payload=messaging.APNSPayload(
                    aps=messaging.Aps(
                        sound=sound,
                        badge=badge,
                        content_available=True,
                    ),
                ),
            ),
        )
        response = messaging.send(message)
        logger.info(f"FCM message sent: {response}")
        return True
    except FirebaseError as e:
        logger.error(f"FCM send failed: {e}")
        return False
    except Exception as e:
        logger.error(f"Unexpected FCM error: {e}")
        return False


def send_multicast_message(
    fcm_tokens: list,
    title: str,
    body: str,
    data: Optional[dict] = None,
) -> dict:
    """Send push notification to multiple devices"""
    if not _firebase_app or not fcm_tokens:
        return {"success": 0, "failure": 0}

    try:
        message = messaging.MulticastMessage(
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            tokens=fcm_tokens,
            android=messaging.AndroidConfig(priority='high'),
        )
        response = messaging.send_each_for_multicast(message)
        return {
            "success": response.success_count,
            "failure": response.failure_count,
        }
    except Exception as e:
        logger.error(f"FCM multicast failed: {e}")
        return {"success": 0, "failure": len(fcm_tokens)}
