"""
Payment admin
"""
from django.contrib import admin
from .models import Wallet, Transaction, PaymentMethod

@admin.register(Wallet)
class WalletAdmin(admin.ModelAdmin):
    list_display = ["user", "balance", "created_at"]
    search_fields = ["user__email"]

@admin.register(Transaction)
class TransactionAdmin(admin.ModelAdmin):
    list_display = ["wallet", "transaction_type", "amount", "status", "created_at"]
    list_filter = ["transaction_type", "status"]

@admin.register(PaymentMethod)
class PaymentMethodAdmin(admin.ModelAdmin):
    list_display = ["name", "method_type", "is_active", "display_order"]
