"""
Driver API URLs
"""
from django.urls import path
from .views import (
    DriverProfileView, GoOnlineView, GoOfflineView,
    UpdateLocationView, AvailableDriversView, DriverShiftsView
)

urlpatterns = [
    path("profile/", DriverProfileView.as_view()),
    path("online/", GoOnlineView.as_view()),
    path("offline/", GoOfflineView.as_view()),
    path("location/", UpdateLocationView.as_view()),
    path("available/", AvailableDriversView.as_view()),
    path("shifts/", DriverShiftsView.as_view()),
]
