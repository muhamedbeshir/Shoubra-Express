"""
CMS API views
"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, IsAdminUser, AllowAny

from ..serializers import BannerSerializer, PageSerializer, AnnouncementSerializer, FAQSerializer
from ..selectors import (
    get_active_banners, get_published_pages, get_page_by_slug,
    get_active_announcements, get_active_faqs, get_faq_categories
)
from ..models import StaticPage


class PublicBannerListView(generics.ListAPIView):
    """List active banners (public)"""
    serializer_class = BannerSerializer
    permission_classes = [AllowAny]
    
    def get_queryset(self):
        return get_active_banners()


class PublicPageDetailView(APIView):
    """Get a published page by slug (public)"""
    permission_classes = [AllowAny]
    
    def get(self, request, slug):
        try:
            page = get_page_by_slug(slug)
            return Response(PageSerializer(page).data)
        except StaticPage.DoesNotExist:
            return Response(
                {'error': 'Page not found'}, 
                status=status.HTTP_404_NOT_FOUND
            )


class PublicPageListView(generics.ListAPIView):
    """List all published pages (public)"""
    serializer_class = PageSerializer
    permission_classes = [AllowAny]
    
    def get_queryset(self):
        return get_published_pages()


class PublicAnnouncementListView(generics.ListAPIView):
    """List active announcements (public)"""
    serializer_class = AnnouncementSerializer
    permission_classes = [AllowAny]
    
    def get_queryset(self):
        target_audience = self.request.query_params.get('audience')
        return get_active_announcements(target_audience)


class PublicFAQListView(generics.ListAPIView):
    """List active FAQs (public)"""
    serializer_class = FAQSerializer
    permission_classes = [AllowAny]
    
    def get_queryset(self):
        category = self.request.query_params.get('category')
        return get_active_faqs(category)


class FAQCategoriesView(APIView):
    """Get distinct FAQ categories (public)"""
    permission_classes = [AllowAny]
    
    def get(self, request):
        categories = get_faq_categories()
        return Response({'categories': list(categories)})
