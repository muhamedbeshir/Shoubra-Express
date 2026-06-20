"""
Saved Lists selectors
"""
from django.db.models import Sum, F
from .models import SavedList, SavedListItem, FrequentItem


def get_user_lists(user):
    """Get all saved lists for a user"""
    return SavedList.objects.filter(user=user).prefetch_related('items__product')


def get_list_by_id(list_id, user):
    """Get a specific saved list with items"""
    return SavedList.objects.prefetch_related(
        'items__product__store',
        'items__product__category',
    ).get(id=list_id, user=user)


def get_default_list(user):
    """Get or create default saved list for a user"""
    list_obj, created = SavedList.objects.get_or_create(
        user=user,
        is_default=True,
        defaults={'name': 'My List', 'name_ar': 'قائمتي'},
    )
    return list_obj


def get_frequent_items(user, limit=20):
    """Get frequently ordered items for a user"""
    return FrequentItem.objects.filter(user=user).select_related(
        'product', 'product__store'
    ).order_by('-order_count')[:limit]


def get_smart_reorder_suggestions(user, limit=10):
    """
    Get smart reorder suggestions based on frequent items
    that haven't been ordered recently but were ordered frequently
    """
    from django.utils import timezone
    from datetime import timedelta

    threshold = timezone.now() - timedelta(days=30)
    return FrequentItem.objects.filter(
        user=user,
        order_count__gte=2,
        last_ordered__lte=threshold,
    ).select_related('product', 'product__store').order_by(
        '-order_count'
    )[:limit]
