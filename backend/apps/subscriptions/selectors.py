"""
Subscription selectors
"""
from django.utils import timezone
from .models import SubscriptionPlan, UserSubscription


def get_subscription_plans():
    """Get all active subscription plans"""
    return SubscriptionPlan.objects.filter(is_active=True)


def get_plan_by_id(plan_id):
    """Get a specific plan by ID"""
    return SubscriptionPlan.objects.get(id=plan_id, is_active=True)


def get_user_subscriptions(user):
    """Get all subscriptions for a user"""
    return UserSubscription.objects.filter(user=user).select_related('plan', 'payment_transaction')


def get_active_subscription(user):
    """Get user's currently active subscription"""
    try:
        return UserSubscription.objects.get(
            user=user,
            is_active=True,
            end_date__gt=timezone.now()
        )
    except UserSubscription.DoesNotExist:
        return None


def get_expired_subscriptions():
    """Get subscriptions that have expired but are still marked active"""
    return UserSubscription.objects.filter(
        is_active=True,
        end_date__lte=timezone.now()
    )
