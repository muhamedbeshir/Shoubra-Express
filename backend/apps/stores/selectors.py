"""
Store selectors
"""
from django.db.models import Q
from .models import Store, StoreEmployee, OperatingHour, ServiceArea

def get_active_stores():
    """Get all active stores"""
    return Store.objects.filter(is_active=True, is_deleted=False)

def get_store_by_id(store_id: str) -> Store:
    """Get store by ID"""
    return Store.objects.get(id=store_id, is_deleted=False)

def get_store_employees(store: Store, is_active: bool = True):
    """Get store employees"""
    return StoreEmployee.objects.filter(store=store, is_active=is_active)

def get_operating_hours(store: Store, day_of_week: int = None):
    """Get operating hours for store"""
    queryset = OperatingHour.objects.filter(store=store)
    if day_of_week is not None:
        queryset = queryset.filter(day_of_week=day_of_week)
    return queryset

def get_service_areas(store: Store):
    """Get service areas for store"""
    return ServiceArea.objects.filter(store=store, is_active=True)

def find_stores_near_location(latitude: float, longitude: float, radius_km: float = 10):
    """Find stores within radius of location (simplified - uses bounding box)"""
    # Simplified calculation - in production use PostGIS
    lat_delta = radius_km / 111.0
    lng_delta = radius_km / (111.0 * 0.86)  # Approximate for Egypt latitude
    
    return Store.objects.filter(
        is_active=True,
        latitude__range=(latitude - lat_delta, latitude + lat_delta),
        longitude__range=(longitude - lng_delta, longitude + lng_delta)
    )
