"""
Payment API views
"""
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, generics
from rest_framework.permissions import IsAuthenticated
from ..serializers import WalletSerializer, TransactionSerializer, PaymentMethodSerializer, DepositSerializer, WithdrawSerializer
from ..services import get_or_create_wallet, deposit, withdraw
from ..selectors import get_wallet_transactions, get_active_payment_methods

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
