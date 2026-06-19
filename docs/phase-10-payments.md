# Phase 10: Payments

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 10 — Payment System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Multi-Payment Support](#2-multi-payment-support)
3. [Wallet System](#3-wallet-system)
4. [Transaction History](#4-transaction-history)
5. [Payment Flow Integration](#5-payment-flow-integration)
6. [Refund Handling](#6-refund-handling)
7. [Commission Calculation](#7-commission-calculation)
8. [API Endpoints Reference](#8-api-endpoints-reference)

---

## 1. Overview

The Payment system supports multiple payment methods including Cash on Delivery (COD), mobile wallets (Vodafone Cash, InstaPay), and the platform's own wallet. It follows the **Strategy Pattern** for payment method handlers as defined in the technical analysis.

### Core Models

| Model | Purpose |
|-------|---------|
| `Wallet` | User wallet with balance |
| `Transaction` | Financial transaction record |
| `PaymentMethod` | Available payment method configuration |

### Supported Payment Methods

| Method | Type Code | Description |
|--------|-----------|-------------|
| Cash on Delivery | `cod` | Pay cash to driver |
| Vodafone Cash | `vodafone_cash` | Mobile wallet transfer |
| InstaPay | `instapay` | Egyptian instant payment |
| Wallet | `wallet` | Platform wallet balance |

---

## 2. Multi-Payment Support

### 2.1 Payment Method Handler Pattern

```python
# apps/payments/handlers/base.py
from abc import ABC, abstractmethod

class PaymentMethodHandler(ABC):
    """Abstract base for payment method handlers"""
    
    @abstractmethod
    def process_payment(self, order, **kwargs) -> dict:
        """Process payment for an order"""
        pass
    
    @abstractmethod
    def process_refund(self, order, amount, **kwargs) -> dict:
        """Process refund for an order"""
        pass
    
    @abstractmethod
    def validate_payment(self, order, **kwargs) -> bool:
        """Validate payment details before processing"""
        pass

# apps/payments/handlers/cod.py
class CashOnDeliveryHandler(PaymentMethodHandler):
    def process_payment(self, order, **kwargs):
        # COD is collected by driver at delivery
        return {'status': 'pending', 'message': 'Payment to be collected on delivery'}
    
    def process_refund(self, order, amount, **kwargs):
        # No refund needed for COD (no money taken)
        return {'status': 'completed', 'message': 'No refund needed for COD'}
    
    def validate_payment(self, order, **kwargs):
        return True  # COD is always valid

# apps/payments/handlers/wallet.py
class WalletHandler(PaymentMethodHandler):
    def process_payment(self, order, **kwargs):
        wallet = order.user.wallet
        if wallet.balance < order.total_amount:
            raise ValidationError("Insufficient wallet balance")
        
        wallet.balance -= order.total_amount
        wallet.save()
        
        Transaction.objects.create(
            wallet=wallet,
            transaction_type='payment',
            amount=order.total_amount,
            status='completed',
            description=f"Payment for order {order.order_number}",
            order=order
        )
        
        return {'status': 'completed', 'message': 'Payment successful'}
    
    def process_refund(self, order, amount, **kwargs):
        wallet = order.user.wallet
        wallet.balance += amount
        wallet.save()
        
        Transaction.objects.create(
            wallet=wallet,
            transaction_type='refund',
            amount=amount,
            status='completed',
            description=f"Refund for order {order.order_number}",
            order=order
        )
        
        return {'status': 'completed', 'message': f'Refund of {amount} processed'}
    
    def validate_payment(self, order, **kwargs):
        wallet = order.user.wallet
        return wallet.balance >= order.total_amount
```

### 2.2 Handler Registry

```python
# apps/payments/handlers/__init__.py
from .cod import CashOnDeliveryHandler
from .wallet import WalletHandler
from .vodafone_cash import VodafoneCashHandler
from .instapay import InstaPayHandler

HANDLER_REGISTRY = {
    'cod': CashOnDeliveryHandler,
    'wallet': WalletHandler,
    'vodafone_cash': VodafoneCashHandler,
    'instapay': InstaPayHandler,
}

def get_payment_handler(method_type):
    handler_class = HANDLER_REGISTRY.get(method_type)
    if not handler_class:
        raise ValueError(f"Unknown payment method: {method_type}")
    return handler_class()
```

### 2.3 Payment Processing Service

```python
@transaction.atomic
def process_order_payment(order):
    """Process payment for an order using its selected payment method"""
    handler = get_payment_handler(order.payment_method.method_type)
    
    # Validate
    if not handler.validate_payment(order):
        order.payment_status = 'failed'
        order.save()
        return {'status': 'failed'}
    
    # Process
    result = handler.process_payment(order)
    
    if result['status'] == 'completed':
        order.payment_status = 'paid'
        order.save()
    
    return result
```

---

## 3. Wallet System

### 3.1 Wallet Model

```python
class Wallet(BaseModel):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='wallet')
    balance = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    
    def __str__(self):
        return f"Wallet: {self.user.email} - {self.balance}"
```

### 3.2 Wallet Operations

```python
@transaction.atomic
def deposit_wallet(user, amount, description="", reference=""):
    """Deposit funds to user wallet"""
    wallet, created = Wallet.objects.get_or_create(user=user)
    
    wallet.balance += amount
    wallet.save()
    
    Transaction.objects.create(
        wallet=wallet,
        transaction_type='deposit',
        amount=amount,
        status='completed',
        description=description or "Wallet deposit",
        reference=reference,
        completed_at=timezone.now()
    )
    
    return wallet

@transaction.atomic
def withdraw_wallet(user, amount, description=""):
    """Withdraw funds from wallet"""
    wallet = get_object_or_404(Wallet, user=user)
    
    if wallet.balance < amount:
        raise ValidationError("Insufficient balance")
    
    wallet.balance -= amount
    wallet.save()
    
    Transaction.objects.create(
        wallet=wallet,
        transaction_type='withdrawal',
        amount=amount,
        status='completed',
        description=description or "Wallet withdrawal",
        completed_at=timezone.now()
    )
    
    return wallet
```

### 3.3 Wallet Auto-Creation

Wallets are automatically created on first access:

```python
# Signal handler
@receiver(post_save, sender=User)
def create_user_wallet(sender, instance, created, **kwargs):
    if created:
        Wallet.objects.create(user=instance)
```

---

## 4. Transaction History

### 4.1 Transaction Model

```python
class Transaction(BaseModel):
    class TransactionType(models.TextChoices):
        DEPOSIT = 'deposit', 'Deposit'
        WITHDRAWAL = 'withdrawal', 'Withdrawal'
        PAYMENT = 'payment', 'Payment'
        REFUND = 'refund', 'Refund'
        TRANSFER = 'transfer', 'Transfer'
        COMMISSION = 'commission', 'Commission'
    
    class Status(models.TextChoices):
        PENDING = 'pending', 'Pending'
        COMPLETED = 'completed', 'Completed'
        FAILED = 'failed', 'Failed'
        CANCELLED = 'cancelled', 'Cancelled'
    
    wallet = models.ForeignKey(Wallet, on_delete=models.CASCADE, related_name='transactions')
    transaction_type = models.CharField(max_length=20, choices=TransactionType.choices)
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    status = models.CharField(max_length=20, choices=Status.choices, default='pending')
    description = models.TextField(blank=True)
    reference = models.CharField(max_length=100, blank=True)
    order = models.ForeignKey('orders.Order', on_delete=models.SET_NULL, null=True, blank=True, related_name='transactions')
    completed_at = models.DateTimeField(null=True, blank=True)
```

### 4.2 Transaction Queries

```python
def get_wallet_transactions(wallet, page=1, page_size=20):
    """Get paginated transaction history"""
    return wallet.transactions.all().order_by('-created_at')

def get_recent_transactions(user, limit=5):
    """Get recent transactions for dashboard"""
    return Transaction.objects.filter(
        wallet__user=user
    ).select_related('order').order_by('-created_at')[:limit]

def get_transaction_summary(wallet):
    """Get balance summary for wallet"""
    return wallet.transactions.aggregate(
        total_deposits=Sum('amount', filter=Q(transaction_type='deposit', status='completed')),
        total_withdrawals=Sum('amount', filter=Q(transaction_type='withdrawal', status='completed')),
        total_payments=Sum('amount', filter=Q(transaction_type='payment', status='completed')),
        total_refunds=Sum('amount', filter=Q(transaction_type='refund', status='completed')),
    )
```

---

## 5. Payment Flow Integration

### 5.1 Full Payment Flow

```mermaid
sequenceDiagram
    Customer->>Checkout: Select payment method
    Checkout->>Validation: Validate payment method
    alt COD
        Validation->>Order: Create order (pending payment)
        Order->>Driver: Collect payment on delivery
        Driver->>Customer: Receive cash
        Driver->>System: Confirm payment received
        System->>Order: Mark as paid
    else Wallet
        Validation->>Wallet: Check balance
        alt Sufficient
            Wallet->>Order: Deduct amount
            Order->>Customer: Order confirmed (paid)
        else Insufficient
            Wallet->>Customer: Error: insufficient balance
        end
    else Vodafone Cash / InstaPay
        Validation->>Customer: Request mobile payment
        Customer->>PaymentGateway: Complete payment
        PaymentGateway->>System: Webhook callback
        System->>Order: Confirm payment
    end
```

### 5.2 Payment State Machine

```
Created → Pending → Processing → Completed
                         ↓
                      Failed → Retry → Processing
                         ↓
                     Cancelled
```

---

## 6. Refund Handling

### 6.1 Refund Service

```python
@transaction.atomic
def process_refund(order, amount=None, reason=""):
    """Process refund for an order"""
    if not amount:
        amount = order.total_amount
    
    handler = get_payment_handler(order.payment_method.method_type)
    
    # Process refund via handler
    result = handler.process_refund(order, amount)
    
    if result['status'] == 'completed':
        order.payment_status = 'refunded'
        order.save()
        
        # Notify customer
        notify_refund_processed(order, amount)
    
    return result
```

### 6.2 Refund Rules

| Payment Method | Refund Process | Timeline |
|---------------|----------------|----------|
| COD | No refund needed (no money collected) | N/A |
| Wallet | Instant credit to wallet | Immediate |
| Vodafone Cash | Manual transfer | 1-3 business days |
| InstaPay | Manual transfer via bank | 1-3 business days |

---

## 7. Commission Calculation

### 7.1 Commission Model (Earnings)

```python
class DriverEarning(BaseModel):
    driver = models.ForeignKey('drivers.Driver', on_delete=models.CASCADE, related_name='earnings')
    order = models.ForeignKey('orders.Order', on_delete=models.CASCADE)
    delivery_fee = models.DecimalField(max_digits=10, decimal_places=2)
    tip_amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    bonus_amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    total_earning = models.DecimalField(max_digits=12, decimal_places=2)
    is_paid = models.BooleanField(default=False)
    paid_at = models.DateTimeField(null=True, blank=True)
```

### 7.2 Commission Calculation Logic

```python
def calculate_driver_earning(order):
    """Calculate driver earnings for a delivery"""
    base_delivery_fee = order.delivery_fee
    
    # Platform commission on delivery fee (multi-vendor)
    if order.store_mode == 'multi_vendor':
        commission = base_delivery_fee * Decimal('0.10')  # 10% platform fee
        driver_earning = base_delivery_fee - commission
    else:
        # In single store mode, driver gets full delivery fee
        driver_earning = base_delivery_fee
    
    return driver_earning

def calculate_store_commission(order):
    """Calculate platform commission from store (multi-vendor only)"""
    commission = Decimal('0.00')
    
    if order.store_mode == 'multi_vendor':
        commission = order.subtotal * (order.store.commission_rate / 100)
    
    return commission
```

---

## 8. API Endpoints Reference

### 8.1 Payment Method Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/payments/methods/` | Bearer | List available payment methods |
| GET | `/api/v1/payments/methods/{id}/` | Bearer | Payment method detail |

### 8.2 Wallet Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/payments/wallet/` | Bearer | Get wallet balance |
| POST | `/api/v1/payments/wallet/deposit/` | Bearer | Deposit to wallet |
| POST | `/api/v1/payments/wallet/withdraw/` | Bearer | Withdraw from wallet |
| GET | `/api/v1/payments/wallet/transactions/` | Bearer | Transaction history |
| GET | `/api/v1/payments/wallet/transactions/{id}/` | Bearer | Transaction detail |
| GET | `/api/v1/payments/wallet/summary/` | Bearer | Balance summary |

### 8.3 Payment Processing Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/payments/pay/{order_id}/` | Bearer | Process payment for order |
| POST | `/api/v1/payments/refund/{order_id}/` | Admin | Refund order payment |
| GET | `/api/v1/payments/history/` | Bearer | Payment history |

### 8.4 Driver Earnings Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/payments/earnings/` | Driver | My earnings |
| GET | `/api/v1/payments/earnings/summary/` | Driver | Earnings summary |
| POST | `/api/v1/payments/earnings/withdraw/` | Driver | Withdraw earnings |

### 8.5 Response Examples

**Wallet Balance:**

```json
GET /api/v1/payments/wallet/
{
    "success": true,
    "data": {
        "id": "wallet-uuid",
        "balance": "250.50",
        "currency": "EGP"
    }
}
```

**Transaction History:**

```json
GET /api/v1/payments/wallet/transactions/
{
    "success": true,
    "data": [
        {
            "id": "txn-uuid",
            "transaction_type": "payment",
            "amount": "-181.00",
            "status": "completed",
            "description": "Payment for order SE-20260619-00001",
            "created_at": "2026-06-19T18:30:00+02:00",
            "completed_at": "2026-06-19T18:30:05+02:00"
        },
        {
            "id": "txn-uuid",
            "transaction_type": "deposit",
            "amount": "+500.00",
            "status": "completed",
            "description": "Wallet deposit via Vodafone Cash",
            "created_at": "2026-06-19T10:00:00+02:00"
        }
    ],
    "meta": {
        "page": 1,
        "page_size": 20,
        "total": 12
    }
}
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 9: Orders System](/docs/phase-9-orders-system.md)
- [Phase 11: Driver System](/docs/phase-11-driver-system.md)
- [Phase 13: Admin Dashboard APIs](/docs/phase-13-admin-dashboard-apis.md)
