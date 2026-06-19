"""
CMS API URLs
"""
from django.urls import path
from .views import (
    PublicBannerListView,
    PublicPageDetailView,
    PublicPageListView,
    PublicAnnouncementListView,
    PublicFAQListView,
    FAQCategoriesView
)

urlpatterns = [
    path('banners/', PublicBannerListView.as_view()),
    path('pages/', PublicPageListView.as_view()),
    path('pages/<slug:slug>/', PublicPageDetailView.as_view()),
    path('announcements/', PublicAnnouncementListView.as_view()),
    path('faqs/', PublicFAQListView.as_view()),
    path('faqs/categories/', FAQCategoriesView.as_view()),
]
