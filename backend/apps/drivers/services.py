"""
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
        lat1, lon1 = radians(float(latitude)), radians(float(longitude))
        lat2, lon2 = radians(float(driver.current_latitude)), radians(float(driver.current_longitude))
        dlon = lon2 - lon1
        dlat = lat2 - lat1
        a = sin(dlat/2)**2 + cos(lat1) * cos(lat2) * sin(dlon/2)**2
        c = 2 * asin(sqrt(a))
        distance = 6371 * c
        if distance <= radius_km:
            result.append((driver, distance))
    result.sort(key=lambda x: x[1])
    return [d for d, _ in result[:limit]]
