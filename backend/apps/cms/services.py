"""
CMS services
"""
from typing import Optional
from django.db import transaction
from django.utils import timezone
from .models import Banner, StaticPage, Announcement, FAQ


@transaction.atomic
def create_banner(
    title: str,
    subtitle: str = "",
    image=None,
    link_type: str = "none",
    link_url: str = "",
    display_order: int = 0,
    is_active: bool = True,
    valid_from=None,
    valid_until=None
) -> Banner:
    """Create a new banner"""
    return Banner.objects.create(
        title=title,
        subtitle=subtitle,
        image=image,
        link_type=link_type,
        link_url=link_url,
        display_order=display_order,
        is_active=is_active,
        valid_from=valid_from,
        valid_until=valid_until
    )


@transaction.atomic
def update_banner(banner: Banner, **kwargs) -> Banner:
    """Update a banner"""
    for key, value in kwargs.items():
        if hasattr(banner, key):
            setattr(banner, key, value)
    banner.save()
    return banner


@transaction.atomic
def create_page(
    title: str,
    slug: str,
    content: str,
    meta_description: str = "",
    is_published: bool = True
) -> "StaticPage":
    """Create a new static page"""
    return StaticPage.objects.create(
        title=title,
        slug=slug,
        content=content,
        meta_description=meta_description,
        is_published=is_published
    )


@transaction.atomic
def create_announcement(
    title: str,
    message: str,
    target_audience: str = "all",
    announcement_type: str = "info",
    valid_from=None,
    valid_until=None
) -> Announcement:
    """Create a new announcement"""
    return Announcement.objects.create(
        title=title,
        message=message,
        target_audience=target_audience,
        announcement_type=announcement_type,
        valid_from=valid_from or timezone.now(),
        valid_until=valid_until
    )


@transaction.atomic
def create_faq(question: str, answer: str, category: str = "general", display_order: int = 0) -> FAQ:
    """Create a new FAQ"""
    return FAQ.objects.create(
        question=question,
        answer=answer,
        category=category,
        display_order=display_order,
        is_active=True
    )


def get_active_banners():
    """Get all active banners within valid date range"""
    now = timezone.now()
    return Banner.objects.filter(
        is_active=True
    ).filter(
        models.Q(valid_from__isnull=True) | models.Q(valid_from__lte=now)
    ).filter(
        models.Q(valid_until__isnull=True) | models.Q(valid_until__gte=now)
    ).order_by('display_order')


# Import here to avoid circular imports
from django.db import models
