"""
Subscription services - Business logic
"""
from datetime import timedelta
from django.db import transaction
from django.utils import timezone
from .models import SubscriptionPlan, UserSubscription
from apps.notifications.services import send_notification


@transaction.atomic
def subscribe_user(user, plan_id, auto_renew=True):
    """Subscribe a user to a plan"""
    plan = SubscriptionPlan.objects.get(id=plan_id, is_active=True)

    # Deactivate any existing active subscriptions
    UserSubscription.objects.filter(
        user=user, is_active=True
    ).update(is_active=False)

    # Create new subscription
    subscription = UserSubscription.objects.create(
        user=user,
        plan=plan,
        start_date=timezone.now(),
        end_date=timezone.now() + timedelta(days=plan.duration_days),
        auto_renew=auto_renew,
    )

    send_notification(
        user=user,
        title='اشتراك Pro',
        title_ar='اشتراك Pro',
        body=f'تم تفعيل اشتراك {plan.name_ar} بنجاح',
        body_ar=f'تم تفعيل اشتراك {plan.name_ar} بنجاح',
    )

    return subscription


def get_active_subscription(user):
    """Get user's active subscription"""
    try:
        return UserSubscription.objects.get(
            user=user,
            is_active=True,
            end_date__gt=timezone.now()
        )
    except UserSubscription.DoesNotExist:
        return None


@transaction.atomic
def cancel_subscription(user, subscription_id):
    """Cancel auto-renewal of subscription"""
    subscription = UserSubscription.objects.get(
        id=subscription_id, user=user, is_active=True
    )
    subscription.auto_renew = False
    subscription.save(update_fields=['auto_renew'])
    return subscription


def get_subscription_benefits(user):
    """Get active benefits for a user"""
    subscription = get_active_subscription(user)
    if not subscription:
        return {
            'has_active_subscription': False,
            'free_delivery': False,
            'priority_support': False,
            'discount_percentage': 0,
        }

    features = subscription.plan.features
    return {
        'has_active_subscription': True,
        'plan_name': subscription.plan.name_ar,
        'plan_tier': subscription.plan.tier,
        'days_remaining': subscription.days_remaining(),
        'free_delivery': features.get('free_delivery', False),
        'priority_support': features.get('priority_support', False),
        'discount_percentage': features.get('discount_percentage', 0),
    }
