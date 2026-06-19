"""
Payment services
"""
from decimal import Decimal
from django.db import transaction
from django.utils import timezone
from .models import Wallet, Transaction
from core.exceptions import InsufficientFundsError

@transaction.atomic
def get_or_create_wallet(user):
    wallet, created = Wallet.objects.get_or_create(user=user)
    return wallet

@transaction.atomic
def deposit(wallet: Wallet, amount: Decimal, description: str = "", reference: str = "") -> Transaction:
    txn = Transaction.objects.create(
        wallet=wallet,
        transaction_type=Transaction.TransactionType.DEPOSIT,
        amount=amount,
        status=Transaction.Status.COMPLETED,
        description=description,
        reference=reference,
        completed_at=timezone.now()
    )
    wallet.balance += amount
    wallet.save()
    return txn

@transaction.atomic
def withdraw(wallet: Wallet, amount: Decimal, description: str = "", reference: str = "") -> Transaction:
    if wallet.balance < amount:
        raise InsufficientFundsError()
    
    txn = Transaction.objects.create(
        wallet=wallet,
        transaction_type=Transaction.TransactionType.WITHDRAWAL,
        amount=amount,
        status=Transaction.Status.COMPLETED,
        description=description,
        reference=reference,
        completed_at=timezone.now()
    )
    wallet.balance -= amount
    wallet.save()
    return txn

@transaction.atomic
def process_payment(order, payment_method_code: str) -> bool:
    if payment_method_code == "cod":
        return True
    elif payment_method_code == "wallet":
        wallet = get_or_create_wallet(order.customer)
        if wallet.balance < order.total:
            raise InsufficientFundsError()
        withdraw(wallet, order.total, description=f"Order {order.order_number}", reference=order.order_number)
        Transaction.objects.create(
            wallet=wallet,
            transaction_type=Transaction.TransactionType.PAYMENT,
            amount=order.total,
            status=Transaction.Status.COMPLETED,
            description=f"Payment for order {order.order_number}",
            reference=order.order_number,
            order=order,
            completed_at=timezone.now()
        )
        return True
    elif payment_method_code in ["vodafone_cash", "instapay"]:
        # Mock external payment processing
        Transaction.objects.create(
            wallet=get_or_create_wallet(order.customer),
            transaction_type=Transaction.TransactionType.PAYMENT,
            amount=order.total,
            status=Transaction.Status.COMPLETED,
            description=f"Payment via {payment_method_code} for order {order.order_number}",
            reference=order.order_number,
            order=order,
            completed_at=timezone.now()
        )
        return True
    else:
        raise ValueError(f"Unknown payment method: {payment_method_code}")

@transaction.atomic
def refund_payment(order, amount: Decimal = None) -> bool:
    if amount is None:
        amount = order.total
    
    wallet = get_or_create_wallet(order.customer)
    deposit(wallet, amount, description=f"Refund for order {order.order_number}", reference=f"refund_{order.order_number}")
    
    Transaction.objects.create(
        wallet=wallet,
        transaction_type=Transaction.TransactionType.REFUND,
        amount=amount,
        status=Transaction.Status.COMPLETED,
        description=f"Refund for order {order.order_number}",
        reference=order.order_number,
        order=order,
        completed_at=timezone.now()
    )
    return True
