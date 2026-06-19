"""
Store API URLs
"""
from django.urls import path
from .views import (
    StoreListView, StoreDetailView, StoreCreateView, StoreUpdateView, StoreEmployeesView
)

urlpatterns = [
    path('', StoreListView.as_view(), name='store-list'),
    path('create/', StoreCreateView.as_view(), name='store-create'),
    path('<uuid:store_id>/', StoreDetailView.as_view(), name='store-detail'),
    path('<uuid:store_id>/update/', StoreUpdateView.as_view(), name='store-update'),
    path('<uuid:store_id>/employees/', StoreEmployeesView.as_view(), name='store-employees'),
]
