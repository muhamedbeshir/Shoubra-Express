"""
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
    id_number = models.CharField(_("ID number"), max_length=50, blank=True)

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
