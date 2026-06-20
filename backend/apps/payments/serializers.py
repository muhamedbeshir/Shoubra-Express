"""
Payment serializers
"""
from rest_framework import serializers
from .models import Wallet, Transaction, PaymentMethod, LoyaltyPoints, PointsTransaction

class WalletSerializer(serializers.ModelSerializer):
    class Meta:
        model = Wallet
        fields = ["id", "user", "balance", "created_at"]

class TransactionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Transaction
        fields = "__all__"

class PaymentMethodSerializer(serializers.ModelSerializer):
    class Meta:
        model = PaymentMethod
        fields = ["id", "name", "method_type", "is_active"]

class DepositSerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=12, decimal_places=2)
    description = serializers.CharField(required=False, allow_blank=True)

class WithdrawSerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=12, decimal_places=2)
    description = serializers.CharField(required=False, allow_blank=True)


# ---- Loyalty Points Serializers ---- #

class LoyaltyPointsSerializer(serializers.ModelSerializer):
    tier_display = serializers.SerializerMethodField()

    class Meta:
        model = LoyaltyPoints
        fields = ['id', 'points', 'lifetime_points', 'tier', 'tier_display', 'updated_at']

    def get_tier_display(self, obj):
        from .services import get_tier_name
        return get_tier_name(obj.tier)


class PointsTransactionSerializer(serializers.ModelSerializer):
    transaction_type_display = serializers.CharField(source='get_transaction_type_display', read_only=True)

    class Meta:
        model = PointsTransaction
        fields = [
            'id', 'points', 'transaction_type', 'transaction_type_display',
            'reference', 'description', 'description_ar', 'created_at',
        ]
        read_only_fields = fields


class RedeemPointsSerializer(serializers.Serializer):
    points = serializers.IntegerField(min_value=100)


class EarnPointsSerializer(serializers.Serializer):
    amount_spent = serializers.DecimalField(max_digits=12, decimal_places=2)
    order_id = serializers.CharField(required=False, allow_blank=True)
