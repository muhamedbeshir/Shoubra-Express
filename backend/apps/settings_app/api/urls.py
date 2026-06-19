"""Platform settings API URLs"""
from django.urls import path
from .views import (
    PlatformSettingListView, PlatformSettingUpdateView,
    StoreModeView, FeatureFlagListView, FeatureFlagToggleView
)

urlpatterns = [
    path('settings/', PlatformSettingListView.as_view()),
    path('settings/<str:key>/', PlatformSettingUpdateView.as_view()),
    path('store-mode/', StoreModeView.as_view()),
    path('feature-flags/', FeatureFlagListView.as_view()),
    path('feature-flags/<str:name>/toggle/', FeatureFlagToggleView.as_view()),
]
