"""
Payment API views
"""
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, generics
from rest_framework.permissions import IsAuthenticated
from ..serializers import (
    WalletSerializer, TransactionSerializer, PaymentMethodSerializer,
    DepositSerializer, WithdrawSerializer, LoyaltyPointsSerializer,
    PointsTransactionSerializer, RedeemPointsSerializer, EarnPointsSerializer,
)
from ..services import (
    get_or_create_wallet, deposit, withdraw, earn_points,
    redeem_points, get_or_create_loyalty, get_tier_name,
)
from ..selectors import (
    get_wallet_transactions, get_active_payment_methods,
    get_user_loyalty, get_points_transactions, get_points_balance,
)

class WalletView(APIView):
    permission_classes = [IsAuthenticated]
    
    def get(self, request):
        wallet = get_or_create_wallet(request.user)
        return Response(WalletSerializer(wallet).data)

class DepositView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = DepositSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        wallet = get_or_create_wallet(request.user)
        try:
            txn = deposit(wallet, serializer.validated_data["amount"], description=serializer.validated_data.get("description", ""))
            return Response(TransactionSerializer(txn).data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class WithdrawView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = WithdrawSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        wallet = get_or_create_wallet(request.user)
        try:
            txn = withdraw(wallet, serializer.validated_data["amount"], description=serializer.validated_data.get("description", ""))
            return Response(TransactionSerializer(txn).data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class TransactionListView(generics.ListAPIView):
    serializer_class = TransactionSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        wallet = get_or_create_wallet(self.request.user)
        return get_wallet_transactions(wallet)

class PaymentMethodListView(generics.ListAPIView):
    serializer_class = PaymentMethodSerializer
    permission_classes = []
    
    def get_queryset(self):
        return get_active_payment_methods()


# ---- Loyalty Points Views ---- #

class LoyaltyPointsView(APIView):
    """Get current loyalty points and tier"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        balance = get_points_balance(request.user)
        return Response(balance)


class PointsTransactionListView(generics.ListAPIView):
    """Get points transaction history"""
    serializer_class = PointsTransactionSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return get_points_transactions(self.request.user)


class RedeemPointsView(APIView):
    """Redeem points for discount"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = RedeemPointsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            loyalty, txn, discount_value = redeem_points(
                request.user,
                serializer.validated_data['points'],
            )
            return Response({
                'status': 'success',
                'points_redeemed': serializer.validated_data['points'],
                'discount_value': discount_value,
                'remaining_points': loyalty.points,
                'transaction': PointsTransactionSerializer(txn).data,
            })
        except ValueError as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST,
            )


class EarnPointsView(APIView):
    """Earn points (typically called after order completion)"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = EarnPointsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            result = earn_points(
                request.user,
                amount_spent=serializer.validated_data['amount_spent'],
                order_id=serializer.validated_data.get('order_id', ''),
            )
            if result:
                loyalty, txn = result
                return Response({
                    'status': 'success',
                    'points_earned': txn.points,
                    'total_points': loyalty.points,
                    'tier': loyalty.tier,
                    'tier_display': get_tier_name(loyalty.tier),
                })
            return Response({'status': 'success', 'points_earned': 0})
        except Exception as e:
            return Response(
                {'error': str(e)},
                status=status.HTTP_400_BAD_REQUEST,
            )
