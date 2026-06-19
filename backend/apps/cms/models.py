"""
Content Management System for marketing and information
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class Banner(BaseModel):
    """Marketing banners for homepage and other pages"""
    class BannerPosition(models.TextChoices):
        HOME_TOP = 'home_top', _('Home Top')
        HOME_MIDDLE = 'home_middle', _('Home Middle')
        CATEGORY_TOP = 'category_top', _('Category Top')
        STORE_TOP = 'store_top', _('Store Top')
    
    title = models.CharField(_('title'), max_length=200)
    title_ar = models.CharField(_('title (Arabic)'), max_length=200, blank=True)
    subtitle = models.CharField(_('subtitle'), max_length=500, blank=True)
    subtitle_ar = models.CharField(_('subtitle (Arabic)'), max_length=500, blank=True)
    
    image = models.ImageField(_('image'), upload_to='banners/')
    image_ar = models.ImageField(_('image (Arabic)'), upload_to='banners/', blank=True, null=True)
    
    link_url = models.URLField(_('link URL'), blank=True)
    link_type = models.CharField(
        _('link type'),
        max_length=50,
        choices=[
            ('product', _('Product')),
            ('category', _('Category')),
            ('store', _('Store')),
            ('external', _('External URL')),
            ('none', _('No Link'))
        ],
        default='none'
    )
    
    position = models.CharField(
        _('position'),
        max_length=30,
        choices=BannerPosition.choices,
        default=BannerPosition.HOME_TOP
    )
    
    display_order = models.IntegerField(_('display order'), default=0)
    is_active = models.BooleanField(_('active'), default=True)
    
    valid_from = models.DateTimeField(_('valid from'), null=True, blank=True)
    valid_until = models.DateTimeField(_('valid until'), null=True, blank=True)
    
    class Meta:
        verbose_name = _('banner')
        verbose_name_plural = _('banners')
        ordering = ['display_order', '-created_at']
        indexes = [
            models.Index(fields=['position', 'is_active']),
        ]
    
    def __str__(self):
        return self.title


class StaticPage(BaseModel):
    """Static content pages (About, Terms, Privacy, etc.)"""
    slug = models.SlugField(_('slug'), max_length=100, unique=True)
    title = models.CharField(_('title'), max_length=200)
    title_ar = models.CharField(_('title (Arabic)'), max_length=200, blank=True)
    
    content = models.TextField(_('content'))
    content_ar = models.TextField(_('content (Arabic)'), blank=True)
    
    meta_description = models.CharField(_('meta description'), max_length=500, blank=True)
    meta_description_ar = models.CharField(_('meta description (Arabic)'), max_length=500, blank=True)
    
    is_published = models.BooleanField(_('published'), default=True)
    show_in_menu = models.BooleanField(_('show in menu'), default=False)
    display_order = models.IntegerField(_('display order'), default=0)
    
    class Meta:
        verbose_name = _('static page')
        verbose_name_plural = _('static pages')
        ordering = ['display_order', 'title']
    
    def __str__(self):
        return self.title


class FAQ(BaseModel):
    """Frequently Asked Questions"""
    question = models.CharField(_('question'), max_length=500)
    question_ar = models.CharField(_('question (Arabic)'), max_length=500, blank=True)
    answer = models.TextField(_('answer'))
    answer_ar = models.TextField(_('answer (Arabic)'), blank=True)
    
    category = models.CharField(_('category'), max_length=100, blank=True)
    display_order = models.IntegerField(_('display order'), default=0)
    is_active = models.BooleanField(_('active'), default=True)
    
    class Meta:
        verbose_name = _('FAQ')
        verbose_name_plural = _('FAQs')
        ordering = ['display_order', 'question']
        indexes = [
            models.Index(fields=['category', 'is_active']),
        ]
    
    def __str__(self):
        return self.question


class Announcement(BaseModel):
    """System announcements and notifications"""
    title = models.CharField(_('title'), max_length=200)
    title_ar = models.CharField(_('title (Arabic)'), max_length=200, blank=True)
    message = models.TextField(_('message'))
    message_ar = models.TextField(_('message (Arabic)'), blank=True)
    
    announcement_type = models.CharField(
        _('type'),
        max_length=30,
        choices=[
            ('info', _('Information')),
            ('warning', _('Warning')),
            ('success', _('Success')),
            ('promotion', _('Promotion'))
        ],
        default='info'
    )
    
    target_audience = models.CharField(
        _('target audience'),
        max_length=30,
        choices=[
            ('all', _('All Users')),
            ('customers', _('Customers Only')),
            ('drivers', _('Drivers Only')),
            ('stores', _('Store Owners Only'))
        ],
        default='all'
    )
    
    is_active = models.BooleanField(_('active'), default=True)
    valid_from = models.DateTimeField(_('valid from'))
    valid_until = models.DateTimeField(_('valid until'))
    
    class Meta:
        verbose_name = _('announcement')
        verbose_name_plural = _('announcements')
        ordering = ['-valid_from']
        indexes = [
            models.Index(fields=['is_active', 'valid_from', 'valid_until']),
        ]
    
    def __str__(self):
        return self.title
