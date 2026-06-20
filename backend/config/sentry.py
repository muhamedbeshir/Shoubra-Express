"""Sentry configuration for Shoubra Express."""

import sentry_sdk
from sentry_sdk.integrations.django import DjangoIntegration
from sentry_sdk.integrations.celery import CeleryIntegration
from sentry_sdk.integrations.redis import RedisIntegration


def init_sentry(dsn: str, environment: str = "production") -> None:
    """Initialize Sentry SDK with Django+Celery+Redis integrations."""
    if not dsn:
        return
    
    sentry_sdk.init(
        dsn=dsn,
        integrations=[
            DjangoIntegration(),
            CeleryIntegration(),
            RedisIntegration(),
        ],
        environment=environment,
        traces_sample_rate=0.2,  # 20% of transactions
        send_default_pii=True,   # Send user info for debugging
        attach_stacktrace=True,
    )
