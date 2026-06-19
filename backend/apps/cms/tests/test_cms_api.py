"""
Tests for CMS API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from django.utils import timezone
from datetime import timedelta


class TestBanners:
    """Test banner listing."""

    def test_banner_list(self, db, api_client):
        """List active banners (public)."""
        from apps.cms.models import Banner
        Banner.objects.create(
            title='Test Banner',
            title_ar='بانر اختبار',
            image='banners/test.jpg',
            position='home_top',
            is_active=True,
            display_order=1,
        )
        url = '/api/v1/cms/banners/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_banner_list_inactive(self, db, api_client):
        """Inactive banners should not appear in list."""
        from apps.cms.models import Banner
        Banner.objects.create(
            title='Inactive Banner',
            image='banners/inactive.jpg',
            position='home_top',
            is_active=False,
        )
        url = '/api/v1/cms/banners/'
        response = api_client.get(url, format='json')
        titles = [b['title'] for b in response.data['results']]
        assert 'Inactive Banner' not in titles


class TestStaticPages:
    """Test static page listing and detail."""

    def test_page_detail(self, db, api_client):
        """Get a published page by slug."""
        from apps.cms.models import StaticPage
        StaticPage.objects.create(
            slug='about-us',
            title='About Us',
            content='This is the about page.',
            is_published=True,
        )
        url = '/api/v1/cms/pages/about-us/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['title'] == 'About Us'

    def test_page_detail_not_found(self, db, api_client):
        """Get a non-existent page returns 404."""
        url = '/api/v1/cms/pages/nonexistent-page/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND

    def test_page_detail_unpublished(self, db, api_client):
        """Unpublished page should not be accessible."""
        from apps.cms.models import StaticPage
        StaticPage.objects.create(
            slug='draft-page',
            title='Draft',
            content='Draft content',
            is_published=False,
        )
        url = '/api/v1/cms/pages/draft-page/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND

    def test_page_list(self, db, api_client):
        """List all published pages."""
        from apps.cms.models import StaticPage
        StaticPage.objects.create(
            slug='terms',
            title='Terms of Service',
            content='Terms content.',
            is_published=True,
        )
        StaticPage.objects.create(
            slug='privacy',
            title='Privacy Policy',
            content='Privacy content.',
            is_published=True,
        )
        url = '/api/v1/cms/pages/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 2


class TestFAQ:
    """Test FAQ listing."""

    def test_faq_list(self, db, api_client):
        """List active FAQs."""
        from apps.cms.models import FAQ
        FAQ.objects.create(
            question='How do I order?',
            answer='You can order through the app.',
            is_active=True,
        )
        url = '/api/v1/cms/faqs/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_faq_list_by_category(self, db, api_client):
        """Filter FAQs by category."""
        from apps.cms.models import FAQ
        FAQ.objects.create(
            question='Delivery question?',
            answer='Delivery takes 30 minutes.',
            category='delivery',
            is_active=True,
        )
        url = '/api/v1/cms/faqs/'
        response = api_client.get(url, {'category': 'delivery'}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1


class TestAnnouncements:
    """Test announcement listing."""

    def test_announcement_list(self, db, api_client):
        """List active announcements (public)."""
        from apps.cms.models import Announcement
        Announcement.objects.create(
            title='System Maintenance',
            message='System will be down tonight.',
            announcement_type='warning',
            target_audience='all',
            is_active=True,
            valid_from=timezone.now() - timedelta(days=1),
            valid_until=timezone.now() + timedelta(days=1),
        )
        url = '/api/v1/cms/announcements/'
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1
