"""
Dashboard views for admin and store panels.
Serves Django templates converted from standalone HTML prototypes.
"""
from django.contrib.admin.views.decorators import staff_member_required
from django.contrib.auth.decorators import login_required
from django.utils.decorators import method_decorator
from django.views.generic import TemplateView


class BaseAdminView(TemplateView):
    """Base view for admin dashboard pages with staff_member_required."""
    
    @method_decorator(staff_member_required)
    def dispatch(self, *args, **kwargs):
        return super().dispatch(*args, **kwargs)
    
    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['active_page'] = self.active_page_name
        return context


class BaseStoreView(TemplateView):
    """Base view for store dashboard pages with login_required."""
    
    @method_decorator(login_required)
    def dispatch(self, *args, **kwargs):
        return super().dispatch(*args, **kwargs)
    
    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['active_page'] = self.active_page_name
        return context


# ─── Admin Dashboard Views ───

class AdminDashboardView(BaseAdminView):
    template_name = 'admin/dashboard.html'
    active_page_name = 'dashboard'


class AdminAnalyticsView(BaseAdminView):
    template_name = 'admin/analytics.html'
    active_page_name = 'analytics'


class AdminStoresView(BaseAdminView):
    template_name = 'admin/stores.html'
    active_page_name = 'stores'


class AdminStoreDetailsView(BaseAdminView):
    template_name = 'admin/store-details.html'
    active_page_name = 'store-details'


class AdminUsersView(BaseAdminView):
    template_name = 'admin/users.html'
    active_page_name = 'users'


class AdminCustomersView(BaseAdminView):
    template_name = 'admin/customers.html'
    active_page_name = 'customers'


class AdminDriversView(BaseAdminView):
    template_name = 'admin/drivers.html'
    active_page_name = 'drivers'


class AdminProductsView(BaseAdminView):
    template_name = 'admin/products.html'
    active_page_name = 'products'


class AdminCategoriesView(BaseAdminView):
    template_name = 'admin/categories.html'
    active_page_name = 'categories'


class AdminOrdersView(BaseAdminView):
    template_name = 'admin/orders.html'
    active_page_name = 'orders'


class AdminPaymentsView(BaseAdminView):
    template_name = 'admin/payments.html'
    active_page_name = 'payments'


class AdminWalletsView(BaseAdminView):
    template_name = 'admin/wallets.html'
    active_page_name = 'wallets'


class AdminCommissionsView(BaseAdminView):
    template_name = 'admin/commissions.html'
    active_page_name = 'commissions'


class AdminCouponsView(BaseAdminView):
    template_name = 'admin/coupons.html'
    active_page_name = 'coupons'


class AdminCmsView(BaseAdminView):
    template_name = 'admin/cms.html'
    active_page_name = 'cms'


class AdminNotificationsView(BaseAdminView):
    template_name = 'admin/notifications.html'
    active_page_name = 'notifications'


class AdminAuditLogsView(BaseAdminView):
    template_name = 'admin/audit-logs.html'
    active_page_name = 'audit-logs'


class AdminRolesView(BaseAdminView):
    template_name = 'admin/roles.html'
    active_page_name = 'roles'


class AdminPermissionsView(BaseAdminView):
    template_name = 'admin/permissions.html'
    active_page_name = 'permissions'


class AdminSettingsView(BaseAdminView):
    template_name = 'admin/settings.html'
    active_page_name = 'settings'


class AdminFeatureFlagsView(BaseAdminView):
    template_name = 'admin/feature-flags.html'
    active_page_name = 'feature-flags'


# ─── Store Dashboard Views ───

class StoreDashboardView(BaseStoreView):
    template_name = 'store/dashboard.html'
    active_page_name = 'dashboard'


class StoreOrdersView(BaseStoreView):
    template_name = 'store/orders.html'
    active_page_name = 'orders'


class StoreOrderDetailsView(BaseStoreView):
    template_name = 'store/order-details.html'
    active_page_name = 'orders'


class StoreProductsView(BaseStoreView):
    template_name = 'store/products.html'
    active_page_name = 'products'


class StoreAddProductView(BaseStoreView):
    template_name = 'store/add-product.html'
    active_page_name = 'products'


class StoreEditProductView(BaseStoreView):
    template_name = 'store/edit-product.html'
    active_page_name = 'products'


class StoreCategoriesView(BaseStoreView):
    template_name = 'store/categories.html'
    active_page_name = 'categories'


class StoreInventoryView(BaseStoreView):
    template_name = 'store/inventory.html'
    active_page_name = 'inventory'


class StoreCustomersView(BaseStoreView):
    template_name = 'store/customers.html'
    active_page_name = 'customers'


class StoreCouponsView(BaseStoreView):
    template_name = 'store/coupons.html'
    active_page_name = 'coupons'


class StoreDiscountsView(BaseStoreView):
    template_name = 'store/discounts.html'
    active_page_name = 'discounts'


class StoreEmployeesView(BaseStoreView):
    template_name = 'store/employees.html'
    active_page_name = 'employees'


class StorePermissionsView(BaseStoreView):
    template_name = 'store/permissions.html'
    active_page_name = 'permissions'


class StoreReportsView(BaseStoreView):
    template_name = 'store/reports.html'
    active_page_name = 'reports'


class StoreAnalyticsView(BaseStoreView):
    template_name = 'store/analytics.html'
    active_page_name = 'analytics'


class StoreNotificationsView(BaseStoreView):
    template_name = 'store/notifications.html'
    active_page_name = 'notifications'


class StoreSupportView(BaseStoreView):
    template_name = 'store/support.html'
    active_page_name = 'support'


class StoreSettingsView(BaseStoreView):
    template_name = 'store/settings.html'
    active_page_name = 'settings'
