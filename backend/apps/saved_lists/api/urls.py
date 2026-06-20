"""
Saved Lists API URLs
"""
from django.urls import path
from .views import (
    SavedListListView, SavedListCreateView, SavedListDetailView,
    AddItemToListView, RemoveItemFromListView, ReorderListView,
    FrequentItemsListView, SmartReorderSuggestionsView,
)

urlpatterns = [
    path('', SavedListListView.as_view(), name='saved-lists'),
    path('create/', SavedListCreateView.as_view(), name='saved-list-create'),
    path('<uuid:list_id>/', SavedListDetailView.as_view(), name='saved-list-detail'),
    path('<uuid:list_id>/add-item/', AddItemToListView.as_view(), name='saved-list-add-item'),
    path('<uuid:list_id>/remove-item/<uuid:item_id>/', RemoveItemFromListView.as_view(), name='saved-list-remove-item'),
    path('<uuid:list_id>/reorder/', ReorderListView.as_view(), name='saved-list-reorder'),
    path('frequent-items/', FrequentItemsListView.as_view(), name='frequent-items'),
    path('smart-reorder/', SmartReorderSuggestionsView.as_view(), name='smart-reorder'),
]
