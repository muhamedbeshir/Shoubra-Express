"""
Payment selectors
"""
from .models import Wallet, Transaction, PaymentMethod

def get_user_wallet(user):
    try:
        return Wallet.objects.get(user=user)
    except Wallet.DoesNotExist:
        return None

def get_wallet_transactions(wallet, limit=50):
    return Transaction.objects.filter(wallet=wallet).order_by("-created_at")[:limit]

def get_active_payment_methods():
    return PaymentMethod.objects.filter(is_active=True)


# ---- Loyalty Points Selectors ---- #

def get_user_loyalty(user):
    """Get loyalty points for a user"""
    from .models import LoyaltyPoints, PointsTransaction
    try:
        return LoyaltyPoints.objects.get(user=user)
    except LoyaltyPoints.DoesNotExist:
        return None


def get_points_transactions(user, limit=50):
    """Get points transaction history for a user"""
    from .models import PointsTransaction
    return PointsTransaction.objects.filter(user=user).order_by('-created_at')[:limit]


def get_points_balance(user):
    """Get current points balance with tier info"""
    from .models import LoyaltyPoints
    try:
        loyalty = LoyaltyPoints.objects.get(user=user)
        from .services import get_tier_name
        return {
            'points': loyalty.points,
            'lifetime_points': loyalty.lifetime_points,
            'tier': loyalty.tier,
            'tier_display': get_tier_name(loyalty.tier),
        }
    except LoyaltyPoints.DoesNotExist:
        return {
            'points': 0,
            'lifetime_points': 0,
            'tier': 'bronze',
            'tier_display': 'برونزي',
        }
