"""
Orders API URLs
"""
from django.urls import path
from .views import (
    OrderListView, StoreOrderListView, OrderDetailView,
    CreateOrderView, UpdateOrderStatusView
)

urlpatterns = [
    path('', OrderListView.as_view(), name='order-list'),
    path('create/', CreateOrderView.as_view(), name='order-create'),
    path('<uuid:order_id>/', OrderDetailView.as_view(), name='order-detail'),
    path('<uuid:order_id>/status/', UpdateOrderStatusView.as_view(), name='order-status-update'),
    path('store/<uuid:store_id>/', StoreOrderListView.as_view(), name='store-order-list'),
]
