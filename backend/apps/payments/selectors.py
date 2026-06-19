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
