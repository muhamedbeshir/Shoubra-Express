"""
Subscription exceptions
"""
from core.exceptions import ServiceValidationError


class SubscriptionError(ServiceValidationError):
    """Base subscription exception"""
    def __init__(self, message="Subscription error"):
        super().__init__(message, code='subscription_error')


class PlanNotFoundError(SubscriptionError):
    """Raised when subscription plan is not found"""
    def __init__(self, message="Subscription plan not found"):
        super().__init__(message)
        self.code = 'plan_not_found'


class NoActiveSubscriptionError(SubscriptionError):
    """Raised when user has no active subscription"""
    def __init__(self, message="No active subscription"):
        super().__init__(message)
        self.code = 'no_active_subscription'
