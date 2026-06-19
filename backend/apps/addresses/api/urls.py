"""
Addresses API URLs
"""
from django.urls import path
from .views import AddressListView, AddressDetailView, SetDefaultAddressView

urlpatterns = [
    path('', AddressListView.as_view(), name='address-list'),
    path('<uuid:address_id>/', AddressDetailView.as_view(), name='address-detail'),
    path('<uuid:address_id>/set-default/', SetDefaultAddressView.as_view(), name='address-set-default'),
]
