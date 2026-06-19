"""
Store models
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel
from django.conf import settings

class Store(BaseModel):
    """Store model"""
    name = models.CharField(_('name'), max_length=200)
    name_ar = models.CharField(_('name (Arabic)'), max_length=200, blank=True)
    description = models.TextField(_('description'), blank=True)
    description_ar = models.TextField(_('description (Arabic)'), blank=True)
    
    # Contact
    phone = models.CharField(_('phone'), max_length=20)
    email = models.EmailField(_('email'), blank=True)
    
    # Address
    address = models.TextField(_('address'))
    latitude = models.DecimalField(_('latitude'), max_digits=9, decimal_places=6, null=True, blank=True)
    longitude = models.DecimalField(_('longitude'), max_digits=9, decimal_places=6, null=True, blank=True)
    
    # Operating hours
    opening_time = models.TimeField(_('opening time'))
    closing_time = models.TimeField(_('closing time'))
    
    # Settings
    is_active = models.BooleanField(_('active'), default=True)
    delivery_radius_km = models.DecimalField(_('delivery radius (km)'), max_digits=5, decimal_places=2, default=5.0)
    minimum_order = models.DecimalField(_('minimum order'), max_digits=10, decimal_places=2, default=30.0)
    delivery_fee = models.DecimalField(_('delivery fee'), max_digits=10, decimal_places=2, default=10.0)
    free_delivery_threshold = models.DecimalField(_('free delivery threshold'), max_digits=10, decimal_places=2, null=True, blank=True)
    
    # Commission (for multi-vendor mode)
    commission_rate = models.DecimalField(_('commission rate %'), max_digits=5, decimal_places=2, default=10.0)
    
    # Logo and images
    logo = models.ImageField(_('logo'), upload_to='stores/logos/', blank=True, null=True)
    cover_image = models.ImageField(_('cover image'), upload_to='stores/covers/', blank=True, null=True)
    
    # Owner (for multi-vendor)
    owner = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='owned_stores'
    )
    
    class Meta:
        verbose_name = _('store')
        verbose_name_plural = _('stores')
        ordering = ['name']
        indexes = [
            models.Index(fields=['is_active']),
            models.Index(fields=['name']),
        ]
    
    def __str__(self):
        return self.name
    
    @property
    def is_open(self):
        from django.utils import timezone
        now = timezone.now().time()
        return self.opening_time <= now <= self.closing_time

class StoreEmployee(BaseModel):
    """Store employee model"""
    class Role(models.TextChoices):
        MANAGER = 'manager', _('Manager')
        CASHIER = 'cashier', _('Cashier')
        PICKER = 'picker', _('Picker')
        PACKER = 'packer', _('Packer')
    
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='store_employee'
    )
    store = models.ForeignKey(Store, on_delete=models.CASCADE, related_name='employees')
    role = models.CharField(_('role'), max_length=20, choices=Role.choices, default=Role.PICKER)
    is_active = models.BooleanField(_('active'), default=True)
    
    class Meta:
        verbose_name = _('store employee')
        verbose_name_plural = _('store employees')
        indexes = [
            models.Index(fields=['store', 'is_active']),
        ]
    
    def __str__(self):
        return f"{self.user.email} - {self.store.name}"

class OperatingHour(BaseModel):
    """Store operating hours"""
    class DayOfWeek(models.IntegerChoices):
        MONDAY = 0, _('Monday')
        TUESDAY = 1, _('Tuesday')
        WEDNESDAY = 2, _('Wednesday')
        THURSDAY = 3, _('Thursday')
        FRIDAY = 4, _('Friday')
        SATURDAY = 5, _('Saturday')
        SUNDAY = 6, _('Sunday')
    
    store = models.ForeignKey(Store, on_delete=models.CASCADE, related_name='operating_hours')
    day_of_week = models.IntegerField(_('day of week'), choices=DayOfWeek.choices)
    opening_time = models.TimeField(_('opening time'))
    closing_time = models.TimeField(_('closing time'))
    is_closed = models.BooleanField(_('closed'), default=False)
    
    class Meta:
        verbose_name = _('operating hour')
        verbose_name_plural = _('operating hours')
        unique_together = [['store', 'day_of_week']]
        ordering = ['day_of_week']
    
    def __str__(self):
        return f"{self.store.name} - {self.get_day_of_week_display()}"

class ServiceArea(BaseModel):
    """Store service area (delivery zones)"""
    store = models.ForeignKey(Store, on_delete=models.CASCADE, related_name='service_areas')
    name = models.CharField(_('name'), max_length=200)
    name_ar = models.CharField(_('name (Arabic)'), max_length=200, blank=True)
    polygon = models.JSONField(_('polygon coordinates'))  # GeoJSON format
    delivery_fee = models.DecimalField(_('delivery fee'), max_digits=10, decimal_places=2, default=10.0)
    estimated_delivery_minutes = models.IntegerField(_('estimated delivery (minutes)'), default=30)
    is_active = models.BooleanField(_('active'), default=True)
    
    class Meta:
        verbose_name = _('service area')
        verbose_name_plural = _('service areas')
        ordering = ['name']
    
    def __str__(self):
        return f"{self.store.name} - {self.name}"
