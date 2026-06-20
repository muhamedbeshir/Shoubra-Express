"""
Saved Lists admin
"""
from django.contrib import admin
from .models import SavedList, SavedListItem, FrequentItem


class SavedListItemInline(admin.TabularInline):
    model = SavedListItem
    extra = 1


@admin.register(SavedList)
class SavedListAdmin(admin.ModelAdmin):
    list_display = ['name', 'user', 'items_count', 'is_default', 'total_estimated']
    list_filter = ['is_default']
    search_fields = ['name', 'name_ar', 'user__phone', 'user__email']
    inlines = [SavedListItemInline]


@admin.register(FrequentItem)
class FrequentItemAdmin(admin.ModelAdmin):
    list_display = ['user', 'product', 'order_count', 'last_ordered', 'typical_quantity']
    list_filter = ['last_ordered']
    search_fields = ['user__phone', 'product__name']
    date_hierarchy = 'last_ordered'
