"""
URL configuration for Shoubra Express
"""
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView, SpectacularRedocView

urlpatterns = [
    path('admin/', admin.site.urls),
    
    # Dashboard (Admin & Store Panels)
    path('dashboard/', include('apps.dashboard.urls')),
    
    # API v1
    path('api/v1/auth/', include('apps.accounts.api.urls')),
    path('api/v1/stores/', include('apps.stores.api.urls')),
    path('api/v1/inventory/', include('apps.inventory.api.urls')),
    path('api/v1/products/', include('apps.products.api.urls')),
    path('api/v1/cart/', include('apps.cart.api.urls')),
    path('api/v1/orders/', include('apps.orders.api.urls')),
    path('api/v1/payments/', include('apps.payments.api.urls')),
    path('api/v1/drivers/', include('apps.drivers.api.urls')),
    path('api/v1/notifications/', include('apps.notifications.api.urls')),
    path('api/v1/coupons/', include('apps.coupons.api.urls')),
    path('api/v1/addresses/', include('apps.addresses.api.urls')),
    path('api/v1/settings/', include('apps.settings_app.api.urls')),
    path('api/v1/audit/', include('apps.audit.api.urls')),
    path('api/v1/cms/', include('apps.cms.api.urls')),
    path('api/v1/subscriptions/', include('apps.subscriptions.api.urls')),
    path('api/v1/saved-lists/', include('apps.saved_lists.api.urls')),
    
    # Health check
    path('api/v1/health/', include('core.health_urls')),
    
    # OpenAPI Schema
    path('api/schema/', SpectacularAPIView.as_view(), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
    path('api/redoc/', SpectacularRedocView.as_view(url_name='schema'), name='redoc'),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
    urlpatterns += static(settings.STATIC_URL, document_root=settings.STATIC_ROOT)
