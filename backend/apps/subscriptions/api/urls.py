"""
Subscription API URLs
"""
from django.urls import path
from .views import (
    SubscriptionPlanListView, SubscribeView,
    UserSubscriptionDetailView, UserSubscriptionHistoryView,
    CancelSubscriptionView,
)

urlpatterns = [
    path('plans/', SubscriptionPlanListView.as_view(), name='subscription-plans'),
    path('subscribe/', SubscribeView.as_view(), name='subscription-subscribe'),
    path('my-subscription/', UserSubscriptionDetailView.as_view(), name='my-subscription'),
    path('history/', UserSubscriptionHistoryView.as_view(), name='subscription-history'),
    path('cancel/', CancelSubscriptionView.as_view(), name='subscription-cancel'),
]
