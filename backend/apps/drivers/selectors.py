"""
Driver selectors
"""
from .models import Driver, DriverShift, DriverLocation

def get_driver_by_user(user):
    return Driver.objects.get(user=user)

def get_available_drivers(store=None):
    qs = Driver.objects.filter(status=Driver.Status.ONLINE, documents_verified=True)
    if store:
        qs = qs.filter(assigned_store=store)
    return qs

def get_driver_shifts(driver, limit=10):
    return DriverShift.objects.filter(driver=driver).order_by("-start_time")[:limit]

def get_driver_locations(driver, limit=50):
    return DriverLocation.objects.filter(driver=driver).order_by("-created_at")[:limit]
