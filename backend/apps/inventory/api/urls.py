"""
Inventory API URLs
"""
from django.urls import path
from .views import (
    StockLevelView, StockMovementListView, StockAdjustView,
    InventoryAlertListView, InventoryAlertCreateView
)

urlpatterns = [
    path('stock/', StockLevelView.as_view(), name='stock-level'),
    path('movements/', StockMovementListView.as_view(), name='stock-movements'),
    path('adjust/', StockAdjustView.as_view(), name='stock-adjust'),
    path('alerts/', InventoryAlertListView.as_view(), name='inventory-alerts'),
    path('alerts/create/', InventoryAlertCreateView.as_view(), name='inventory-alert-create'),
]
