#!/usr/bin/env python3
"""
Generate DRIVERS app
"""
import os
from pathlib import Path

BASE_DIR = Path(__file__).parent

def write_file(path, content):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"OK {path}")

print("[==] DRIVERS APP [==]")

write_file(f"{BASE_DIR}/apps/drivers/models.py", '''"""
Driver models
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel

class Driver(BaseModel):
    class Status(models.TextChoices):
        OFFLINE = "offline", _("Offline")
        ONLINE = "online", _("Online")
        BUSY = "busy", _("Busy")
        SUSPENDED = "suspended", _("Suspended")

    class VehicleType(models.TextChoices):
        MOTORCYCLE = "motorcycle", _("Motorcycle")
        CAR = "car", _("Car")
        BICYCLE = "bicycle", _("Bicycle")

    user = models.OneToOneField("accounts.User", on_delete=models.CASCADE, related_name="driver")
    status = models.CharField(_("status"), max_length=20, choices=Status.choices, default=Status.OFFLINE)
    vehicle_type = models.CharField(_("vehicle type"), max_length=20, choices=VehicleType.choices, default=VehicleType.MOTORCYCLE)
    vehicle_plate = models.CharField(_("vehicle plate"), max_length=20, blank=True)
    license_number = models.CharField(_("license number"), max_length=50, blank=True)
    
    # Documents
    id_document = models.ImageField(_("ID document"), upload_to="drivers/documents/", blank=True, null=True)
    license_document = models.ImageField(_("License document"), upload_to="drivers/documents/", blank=True, null=True)
    documents_verified = models.BooleanField(_("documents verified"), default=False)
    
    # Location
    current_latitude = models.DecimalField(_("current latitude"), max_digits=9, decimal_places=6, null=True, blank=True)
    current_longitude = models.DecimalField(_("current longitude"), max_digits=9, decimal_places=6, null=True, blank=True)
    last_location_update = models.DateTimeField(_("last location update"), null=True, blank=True)
    
    # Earnings
    total_earnings = models.DecimalField(_("total earnings"), max_digits=12, decimal_places=2, default=0)
    total_deliveries = models.IntegerField(_("total deliveries"), default=0)
    average_rating = models.DecimalField(_("average rating"), max_digits=3, decimal_places=2, default=0)
    total_ratings = models.IntegerField(_("total ratings"), default=0)
    
    # Performance
    acceptance_rate = models.DecimalField(_("acceptance rate"), max_digits=5, decimal_places=2, default=0)
    completion_rate = models.DecimalField(_("completion rate"), max_digits=5, decimal_places=2, default=0)
    
    # Store assignment
    assigned_store = models.ForeignKey("stores.Store", on_delete=models.SET_NULL, null=True, blank=True, related_name="drivers")
    
    class Meta:
        verbose_name = _("driver")
        verbose_name_plural = _("drivers")
        indexes = [
            models.Index(fields=["status"]),
            models.Index(fields=["user"]),
            models.Index(fields=["assigned_store"]),
        ]

    def __str__(self):
        return f"Driver: {self.user.email}"

    @property
    def is_available(self):
        return self.status == self.Status.ONLINE and self.documents_verified

class DriverShift(BaseModel):
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name="shifts")
    start_time = models.DateTimeField(_("start time"))
    end_time = models.DateTimeField(_("end time"), null=True, blank=True)
    total_deliveries = models.IntegerField(_("total deliveries"), default=0)
    total_earnings = models.DecimalField(_("total earnings"), max_digits=12, decimal_places=2, default=0)
    
    class Meta:
        ordering = ["-start_time"]

class DriverLocation(BaseModel):
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name="locations")
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)
    speed = models.DecimalField(_("speed km/h"), max_digits=5, decimal_places=2, default=0)
    heading = models.DecimalField(_("heading"), max_digits=5, decimal_places=2, default=0)
    
    class Meta:
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["driver", "-created_at"]),
        ]
''')

write_file(f"{BASE_DIR}/apps/drivers/services.py", '''"""
Driver services
"""
from django.db import transaction
from django.utils import timezone
from decimal import Decimal
from .models import Driver, DriverShift, DriverLocation

@transaction.atomic
def create_driver(user, **kwargs):
    from apps.accounts.models import User
    user.role = User.Role.DRIVER
    user.save(update_fields=["role"])
    return Driver.objects.create(user=user, **kwargs)

@transaction.atomic
def driver_go_online(driver: Driver):
    if not driver.documents_verified:
        raise ValueError("Driver documents not verified")
    driver.status = Driver.Status.ONLINE
    driver.save(update_fields=["status"])
    return driver

@transaction.atomic
def driver_go_offline(driver: Driver):
    driver.status = Driver.Status.OFFLINE
    driver.save(update_fields=["status"])
    return driver

@transaction.atomic
def driver_set_busy(driver: Driver):
    driver.status = Driver.Status.BUSY
    driver.save(update_fields=["status"])
    return driver

@transaction.atomic
def update_driver_location(driver: Driver, latitude: Decimal, longitude: Decimal, speed: Decimal = 0, heading: Decimal = 0):
    driver.current_latitude = latitude
    driver.current_longitude = longitude
    driver.last_location_update = timezone.now()
    driver.save(update_fields=["current_latitude", "current_longitude", "last_location_update"])
    
    location = DriverLocation.objects.create(
        driver=driver,
        latitude=latitude,
        longitude=longitude,
        speed=speed,
        heading=heading
    )
    return location

@transaction.atomic
def start_shift(driver: Driver):
    return DriverShift.objects.create(driver=driver, start_time=timezone.now())

@transaction.atomic
def end_shift(driver: Driver):
    shift = driver.shifts.filter(end_time__isnull=True).first()
    if shift:
        shift.end_time = timezone.now()
        shift.save()
    return shift

@transaction.atomic
def complete_delivery(driver: Driver, earnings: Decimal):
    driver.total_deliveries += 1
    driver.total_earnings += earnings
    driver.save(update_fields=["total_deliveries", "total_earnings"])
    
    shift = driver.shifts.filter(end_time__isnull=True).first()
    if shift:
        shift.total_deliveries += 1
        shift.total_earnings += earnings
        shift.save(update_fields=["total_deliveries", "total_earnings"])
    return driver

def find_nearest_drivers(latitude: Decimal, longitude: Decimal, limit=5, radius_km=5):
    """Find nearest available drivers (simplified - production would use PostGIS)"""
    drivers = Driver.objects.filter(
        status=Driver.Status.ONLINE,
        documents_verified=True,
        current_latitude__isnull=False,
        current_longitude__isnull=False,
    )
    # Simple distance calculation
    from math import radians, cos, sin, asin, sqrt
    result = []
    for driver in drivers:
        lat1, lon1 = radians(latitude), radians(longitude)
        lat2, lon2 = radians(float(driver.current_latitude)), radians(float(driver.current_longitude))
        dlon = lon2 - lon1
        dlat = lat2 - lat1
        a = sin(dlat/2)**2 + cos(lat1) * cos(lat2) * sin(dlon/2)**2
        c = 2 * asin(sqrt(a))
        distance = 6371 * c
        if distance