"""
Cart API URLs
"""
from django.urls import path
from .views import (
    CartView, AddToCartView, UpdateCartItemView,
    RemoveFromCartView, ClearCartView
)

urlpatterns = [
    path('', CartView.as_view(), name='cart-detail'),
    path('add/', AddToCartView.as_view(), name='cart-add'),
    path('items/<uuid:item_id>/', UpdateCartItemView.as_view(), name='cart-item-update'),
    path('items/<uuid:item_id>/remove/', RemoveFromCartView.as_view(), name='cart-item-remove'),
    path('clear/', ClearCartView.as_view(), name='cart-clear'),
]
