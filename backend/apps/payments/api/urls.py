"""
Payment API URLs
"""
from django.urls import path
from .views import (
    WalletView, DepositView, WithdrawView, TransactionListView, PaymentMethodListView,
    LoyaltyPointsView, PointsTransactionListView, RedeemPointsView, EarnPointsView,
)

urlpatterns = [
    path("wallet/", WalletView.as_view(), name="wallet"),
    path("wallet/deposit/", DepositView.as_view(), name="deposit"),
    path("wallet/withdraw/", WithdrawView.as_view(), name="withdraw"),
    path("wallet/transactions/", TransactionListView.as_view(), name="transactions"),
    path("methods/", PaymentMethodListView.as_view(), name="payment-methods"),
    path("loyalty/", LoyaltyPointsView.as_view(), name="loyalty-points"),
    path("loyalty/transactions/", PointsTransactionListView.as_view(), name="points-transactions"),
    path("loyalty/redeem/", RedeemPointsView.as_view(), name="redeem-points"),
    path("loyalty/earn/", EarnPointsView.as_view(), name="earn-points"),
]
