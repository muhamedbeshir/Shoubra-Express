"""
CMS selectors
"""
from django.utils import timezone
from .models import Banner, StaticPage, Announcement, FAQ


def get_active_banners():
    """Get all active banners within valid date range"""
    now = timezone.now()
    queryset = Banner.objects.filter(is_active=True)
    queryset = queryset.filter(
        models.Q(valid_from__isnull=True) | models.Q(valid_from__lte=now)
    )
    queryset = queryset.filter(
        models.Q(valid_until__isnull=True) | models.Q(valid_until__gte=now)
    )
    return queryset.order_by('display_order')


def get_published_pages():
    """Get all published pages"""
    return StaticPage.objects.filter(is_published=True, is_deleted=False)


def get_page_by_slug(slug: str):
    """Get a page by its slug"""
    return StaticPage.objects.get(slug=slug, is_published=True, is_deleted=False)


def get_active_announcements(target_audience: str = None):
    """Get active announcements for a target audience"""
    now = timezone.now()
    queryset = Announcement.objects.filter(is_active=True)
    
    if target_audience:
        queryset = queryset.filter(
            models.Q(target_audience=target_audience) | models.Q(target_audience='all')
        )
    
    queryset = queryset.filter(valid_from__lte=now, valid_until__gte=now)
    return queryset.order_by('-created_at')


def get_active_faqs(category: str = None):
    """Get active FAQs, optionally filtered by category"""
    queryset = FAQ.objects.filter(is_active=True, is_deleted=False)
    
    if category:
        queryset = queryset.filter(category=category)
    
    return queryset.order_by('display_order', 'question')


def get_faq_categories():
    """Get distinct FAQ categories"""
    return FAQ.objects.filter(
        is_active=True, is_deleted=False
    ).values_list('category', flat=True).distinct()


from django.db import models
