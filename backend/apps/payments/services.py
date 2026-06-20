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


# ---- Loyalty Points Services ---- #

POINTS_PER_EGP = 10  # 1 point per 10 EGP spent
POINTS_REDEMPTION_RATE = 10  # 100 points = 10 EGP
POINTS_TO_REDEEM = 100  # Minimum points to redeem

TIER_THRESHOLDS = {
    'bronze': 0,
    'silver': 500,
    'gold': 2000,
    'platinum': 5000,
}


def get_or_create_loyalty(user):
    """Get or create loyalty points record for a user"""
    from .models import LoyaltyPoints
    loyalty, created = LoyaltyPoints.objects.get_or_create(user=user)
    return loyalty


@transaction.atomic
def earn_points(user, amount_spent, order_id=None):
    """Calculate and award points based on order amount (1 point per 10 EGP)"""
    from .models import LoyaltyPoints, PointsTransaction

    points_to_award = int(amount_spent / POINTS_PER_EGP)
    if points_to_award <= 0:
        return None

    loyalty = get_or_create_loyalty(user)

    # Update points
    loyalty.points += points_to_award
    loyalty.lifetime_points += points_to_award

    # Check tier upgrade
    new_tier = _calculate_tier(loyalty.lifetime_points)
    if new_tier != loyalty.tier:
        loyalty.tier = new_tier

    loyalty.save()

    # Create transaction record
    txn = PointsTransaction.objects.create(
        user=user,
        points=points_to_award,
        transaction_type=PointsTransaction.TransactionType.EARNED,
        reference=order_id or '',
        description=f'Earned {points_to_award} points from order',
        description_ar=f'تم كسب {points_to_award} نقطة من الطلب',
    )

    return loyalty, txn


@transaction.atomic
def redeem_points(user, points_to_redeem):
    """Redeem points for discount (100 points = 10 EGP)"""
    from .models import LoyaltyPoints, PointsTransaction

    if points_to_redeem < POINTS_TO_REDEEM:
        raise ValueError(f'Minimum redeemable points is {POINTS_TO_REDEEM}')

    loyalty = get_or_create_loyalty(user)

    if loyalty.points < points_to_redeem:
        raise ValueError('Insufficient points')

    # Calculate discount value
    discount_value = (points_to_redeem // POINTS_TO_REDEEM) * POINTS_REDEMPTION_RATE

    # Deduct points
    loyalty.points -= points_to_redeem
    loyalty.save()

    # Create transaction record (negative points)
    txn = PointsTransaction.objects.create(
        user=user,
        points=-points_to_redeem,
        transaction_type=PointsTransaction.TransactionType.SPENT,
        reference='',
        description=f'Redeemed {points_to_redeem} points for {discount_value} EGP discount',
        description_ar=f'تم استبدال {points_to_redeem} نقطة مقابل خصم {discount_value} جنيه',
    )

    return loyalty, txn, discount_value


@transaction.atomic
def award_bonus_points(user, points, reason='', reference=''):
    """Award bonus points (e.g., signup bonus, referral)"""
    from .models import LoyaltyPoints, PointsTransaction

    loyalty = get_or_create_loyalty(user)
    loyalty.points += points
    loyalty.lifetime_points += points

    new_tier = _calculate_tier(loyalty.lifetime_points)
    if new_tier != loyalty.tier:
        loyalty.tier = new_tier

    loyalty.save()

    txn = PointsTransaction.objects.create(
        user=user,
        points=points,
        transaction_type=PointsTransaction.TransactionType.BONUS,
        reference=reference,
        description=reason or f'Bonus {points} points',
        description_ar=f'مكافأة {points} نقطة',
    )

    return loyalty, txn


def _calculate_tier(lifetime_points):
    """Determine loyalty tier based on lifetime points"""
    if lifetime_points >= 5000:
        return 'platinum'
    elif lifetime_points >= 2000:
        return 'gold'
    elif lifetime_points >= 500:
        return 'silver'
    return 'bronze'


def get_tier_name(tier):
    """Get Arabic name for a tier"""
    tiers = {
        'bronze': 'برونزي',
        'silver': 'فضي',
        'gold': 'ذهبي',
        'platinum': 'بلاتيني',
    }
    return tiers.get(tier, tier)
