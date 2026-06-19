"""
CMS admin
"""
from django.contrib import admin
from .models import Banner, StaticPage, Announcement, FAQ


@admin.register(Banner)
class BannerAdmin(admin.ModelAdmin):
    list_display = ['title', 'link_type', 'display_order', 'is_active', 'valid_from', 'valid_until']
    list_filter = ['is_active', 'link_type']
    search_fields = ['title', 'subtitle']
    ordering = ['display_order']


@admin.register(StaticPage)
class StaticPageAdmin(admin.ModelAdmin):
    list_display = ['title', 'slug', 'is_published', 'created_at']
    list_filter = ['is_published']
    search_fields = ['title', 'slug', 'content']
    prepopulated_fields = {'slug': ('title',)}


@admin.register(Announcement)
class AnnouncementAdmin(admin.ModelAdmin):
    list_display = ['title', 'target_audience', 'announcement_type', 'is_active', 'valid_from', 'valid_until']
    list_filter = ['is_active', 'target_audience', 'announcement_type']
    search_fields = ['title', 'message']


@admin.register(FAQ)
class FAQAdmin(admin.ModelAdmin):
    list_display = ['question', 'category', 'display_order', 'is_active']
    list_filter = ['is_active', 'category']
    search_fields = ['question', 'answer']
    ordering = ['display_order']
