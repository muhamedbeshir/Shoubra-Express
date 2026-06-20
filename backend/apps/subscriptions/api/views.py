"""
Subscription API views
"""
from rest_framework import generics, permissions, status
from rest_framework.views import APIView
from rest_framework.response import Response
from ..models import SubscriptionPlan
from ..serializers import (
    SubscriptionPlanSerializer, UserSubscriptionSerializer, SubscribeSerializer
)
from ..services import (
    subscribe_user, get_active_subscription,
    cancel_subscription, get_subscription_benefits
)
from ..selectors import get_subscription_plans, get_user_subscriptions


class SubscriptionPlanListView(generics.ListAPIView):
    """List all active subscription plans"""
    queryset = SubscriptionPlan.objects.filter(is_active=True)
    serializer_class = SubscriptionPlanSerializer
    permission_classes = [permissions.IsAuthenticated]


class SubscribeView(APIView):
    """Subscribe to a plan"""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = SubscribeSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        subscription = subscribe_user(
            user=request.user,
            plan_id=serializer.validated_data['plan_id'],
            auto_renew=serializer.validated_data.get('auto_renew', True),
        )
        return Response(
            UserSubscriptionSerializer(subscription).data,
            status=status.HTTP_201_CREATED
        )


class UserSubscriptionDetailView(APIView):
    """Get user's active subscription details"""
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        benefits = get_subscription_benefits(request.user)
        return Response(benefits)


class UserSubscriptionHistoryView(generics.ListAPIView):
    """Get user's subscription history"""
    serializer_class = UserSubscriptionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return get_user_subscriptions(self.request.user)


class CancelSubscriptionView(APIView):
    """Cancel subscription auto-renewal"""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        subscription = get_active_subscription(request.user)
        if subscription:
            subscription = cancel_subscription(request.user, subscription.id)
            return Response({'status': 'cancelled', 'auto_renew': False})
        return Response(
            {'error': 'No active subscription'},
            status=status.HTTP_404_NOT_FOUND
        )
