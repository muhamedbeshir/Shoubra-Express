"""
Store services
"""
from django.db import transaction
from .models import Store, StoreEmployee, OperatingHour, ServiceArea
from apps.accounts.models import User

def create_store(name: str, phone: str, address: str, opening_time, closing_time, **extra_fields) -> Store:
    """Create a new store"""
    with transaction.atomic():
        store = Store.objects.create(
            name=name,
            phone=phone,
            address=address,
            opening_time=opening_time,
            closing_time=closing_time,
            **extra_fields
        )
        
        # Create default operating hours (Mon-Sun)
        for day in range(7):
            OperatingHour.objects.create(
                store=store,
                day_of_week=day,
                opening_time=opening_time,
                closing_time=closing_time,
                is_closed=False
            )
        
        return store

def add_employee_to_store(user: User, store: Store, role: str = StoreEmployee.Role.PICKER) -> StoreEmployee:
    """Add employee to store"""
    user.role = User.Role.STORE_EMPLOYEE
    user.save(update_fields=['role'])
    
    return StoreEmployee.objects.create(
        user=user,
        store=store,
        role=role,
        is_active=True
    )

def remove_employee_from_store(employee: StoreEmployee):
    """Remove employee from store"""
    employee.is_active = False
    employee.save(update_fields=['is_active'])

def update_store_settings(store: Store, **kwargs) -> Store:
    """Update store settings"""
    for key, value in kwargs.items():
        if hasattr(store, key):
            setattr(store, key, value)
    store.save()
    return store
