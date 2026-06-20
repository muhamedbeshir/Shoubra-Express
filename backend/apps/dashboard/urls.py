"""
Dashboard URL patterns for admin and store panels.
"""
from django.urls import path
from . import views

app_name = 'dashboard'

urlpatterns = [
    # ─── Admin Routes ───
    path('admin/', views.AdminDashboardView.as_view(), name='admin-dashboard'),
    path('admin/analytics/', views.AdminAnalyticsView.as_view(), name='admin-analytics'),
    path('admin/stores/', views.AdminStoresView.as_view(), name='admin-stores'),
    path('admin/store-details/', views.AdminStoreDetailsView.as_view(), name='admin-store-details'),
    path('admin/users/', views.AdminUsersView.as_view(), name='admin-users'),
    path('admin/customers/', views.AdminCustomersView.as_view(), name='admin-customers'),
    path('admin/drivers/', views.AdminDriversView.as_view(), name='admin-drivers'),
    path('admin/products/', views.AdminProductsView.as_view(), name='admin-products'),
    path('admin/categories/', views.AdminCategoriesView.as_view(), name='admin-categories'),
    path('admin/orders/', views.AdminOrdersView.as_view(), name='admin-orders'),
    path('admin/payments/', views.AdminPaymentsView.as_view(), name='admin-payments'),
    path('admin/wallets/', views.AdminWalletsView.as_view(), name='admin-wallets'),
    path('admin/commissions/', views.AdminCommissionsView.as_view(), name='admin-commissions'),
    path('admin/coupons/', views.AdminCouponsView.as_view(), name='admin-coupons'),
    path('admin/cms/', views.AdminCmsView.as_view(), name='admin-cms'),
    path('admin/notifications/', views.AdminNotificationsView.as_view(), name='admin-notifications'),
    path('admin/audit-logs/', views.AdminAuditLogsView.as_view(), name='admin-audit-logs'),
    path('admin/roles/', views.AdminRolesView.as_view(), name='admin-roles'),
    path('admin/permissions/', views.AdminPermissionsView.as_view(), name='admin-permissions'),
    path('admin/settings/', views.AdminSettingsView.as_view(), name='admin-settings'),
    path('admin/feature-flags/', views.AdminFeatureFlagsView.as_view(), name='admin-feature-flags'),

    # ─── Store Routes ───
    path('store/', views.StoreDashboardView.as_view(), name='store-dashboard'),
    path('store/orders/', views.StoreOrdersView.as_view(), name='store-orders'),
    path('store/order-details/', views.StoreOrderDetailsView.as_view(), name='store-order-details'),
    path('store/products/', views.StoreProductsView.as_view(), name='store-products'),
    path('store/add-product/', views.StoreAddProductView.as_view(), name='store-add-product'),
    path('store/edit-product/', views.StoreEditProductView.as_view(), name='store-edit-product'),
    path('store/categories/', views.StoreCategoriesView.as_view(), name='store-categories'),
    path('store/inventory/', views.StoreInventoryView.as_view(), name='store-inventory'),
    path('store/customers/', views.StoreCustomersView.as_view(), name='store-customers'),
    path('store/coupons/', views.StoreCouponsView.as_view(), name='store-coupons'),
    path('store/discounts/', views.StoreDiscountsView.as_view(), name='store-discounts'),
    path('store/employees/', views.StoreEmployeesView.as_view(), name='store-employees'),
    path('store/permissions/', views.StorePermissionsView.as_view(), name='store-permissions'),
    path('store/reports/', views.StoreReportsView.as_view(), name='store-reports'),
    path('store/analytics/', views.StoreAnalyticsView.as_view(), name='store-analytics'),
    path('store/notifications/', views.StoreNotificationsView.as_view(), name='store-notifications'),
    path('store/support/', views.StoreSupportView.as_view(), name='store-support'),
    path('store/settings/', views.StoreSettingsView.as_view(), name='store-settings'),
]
