"""
Factory Boy factories for Shoubra Express test fixtures.
"""
import random
import string
import factory
from factory.django import DjangoModelFactory
from django.utils import timezone
from datetime import timedelta

# ---------------------------------------------------------------------------
# Account factories
# ---------------------------------------------------------------------------

class UserFactory(DjangoModelFactory):
    class Meta:
        model = 'accounts.User'
        django_get_or_create = ('email',)

    username = factory.Sequence(lambda n: f'user{n}@example.com')
    email = factory.Sequence(lambda n: f'user{n}@example.com')
    phone = factory.Sequence(lambda n: f'+2010{str(n).zfill(8)}')
    password = factory.PostGenerationMethodCall('set_password', 'testpass123')
    role = 'customer'
    first_name = factory.Faker('first_name')
    last_name = factory.Faker('last_name')
    is_active = True
    is_verified = False


class AdminFactory(UserFactory):
    role = 'admin'
    is_staff = True
    is_superuser = True


# ---------------------------------------------------------------------------
# Store factories
# ---------------------------------------------------------------------------

class StoreFactory(DjangoModelFactory):
    class Meta:
        model = 'stores.Store'

    name = factory.Sequence(lambda n: f'Store {n}')
    name_ar = factory.Sequence(lambda n: f'متجر {n}')
    phone = factory.Sequence(lambda n: f'+2010{str(n).zfill(8)}')
    email = factory.Sequence(lambda n: f'store{n}@example.com')
    address = factory.Faker('address')
    opening_time = datetime.time(8, 0)
    closing_time = datetime.time(22, 0)
    is_active = True
    delivery_radius_km = 10.0
    minimum_order = 30.0
    delivery_fee = 10.0


# ---------------------------------------------------------------------------
# Category / Product factories
# ---------------------------------------------------------------------------

class CategoryFactory(DjangoModelFactory):
    class Meta:
        model = 'products.Category'

    name = factory.Sequence(lambda n: f'Category {n}')
    name_ar = factory.Sequence(lambda n: f'فئة {n}')
    is_active = True
    display_order = 0

    @factory.post_generation
    def parent(self, create, extracted, **kwargs):
        if not create:
            return
        if extracted:
            self.parent = extracted
            self.save()


class ProductFactory(DjangoModelFactory):
    class Meta:
        model = 'products.Product'

    store = factory.SubFactory(StoreFactory)
    category = factory.SubFactory(CategoryFactory)
    name = factory.Sequence(lambda n: f'Product {n}')
    name_ar = factory.Sequence(lambda n: f'منتج {n}')
    sku = factory.Sequence(lambda n: f'SKU-{n:05d}')
    price = factory.Faker(
        'pydecimal', left_digits=4, right_digits=2, positive=True, min_value=1, max_value=500
    )
    unit_type = 'piece'
    is_active = True
    is_available = True


# ---------------------------------------------------------------------------
# Cart factories
# ---------------------------------------------------------------------------

class CartFactory(DjangoModelFactory):
    class Meta:
        model = 'cart.Cart'

    user = factory.SubFactory(UserFactory)
    store = factory.SubFactory(StoreFactory)


class CartItemFactory(DjangoModelFactory):
    class Meta:
        model = 'cart.CartItem'

    cart = factory.SubFactory(CartFactory)
    product = factory.SubFactory(ProductFactory)
    quantity = factory.Faker('random_int', min=1, max=10)
    unit_price = factory.Faker(
        'pydecimal', left_digits=3, right_digits=2, positive=True, min_value=1, max_value=100
    )


# ---------------------------------------------------------------------------
# Order factories
# ---------------------------------------------------------------------------

class OrderFactory(DjangoModelFactory):
    class Meta:
        model = 'orders.Order'

    user = factory.SubFactory(UserFactory)
    store = factory.SubFactory(StoreFactory)
    subtotal = 100.00
    delivery_fee = 10.00
    discount_amount = 0.00
    total = 110.00
    status = 'pending'
    payment_status = 'pending'


class OrderItemFactory(DjangoModelFactory):
    class Meta:
        model = 'orders.OrderItem'

    order = factory.SubFactory(OrderFactory)
    product = factory.SubFactory(ProductFactory)
    quantity = factory.Faker('random_int', min=1, max=5)
    unit_price = factory.Faker(
        'pydecimal', left_digits=3, right_digits=2, positive=True, min_value=1, max_value=100
    )


# ---------------------------------------------------------------------------
# Address factory
# ---------------------------------------------------------------------------

class AddressFactory(DjangoModelFactory):
    class Meta:
        model = 'addresses.Address'

    user = factory.SubFactory(UserFactory)
    label = 'home'
    governorate = 'Cairo'
    city = 'Cairo'
    district = 'Maadi'
    street = factory.Faker('street_name')
    building = factory.Sequence(lambda n: str(n + 1))
    apartment = factory.Sequence(lambda n: str(n + 1))
    is_default = False
    phone = factory.Sequence(lambda n: f'+2010{str(n).zfill(8)}')


# ---------------------------------------------------------------------------
# Coupon factory
# ---------------------------------------------------------------------------

class CouponFactory(DjangoModelFactory):
    class Meta:
        model = 'coupons.Coupon'

    code = factory.Sequence(lambda n: f'SAVE{n}')
    description = 'Test coupon'
    discount_type = 'percentage'
    discount_value = 10.00
    min_order_amount = 50.00
    max_discount = 30.00
    usage_limit = 100
    per_user_limit = 1
    usage_count = 0
    valid_from = factory.LazyFunction(lambda: timezone.now() - timedelta(days=1))
    valid_until = factory.LazyFunction(lambda: timezone.now() + timedelta(days=30))
    is_active = True


# ---------------------------------------------------------------------------
# Driver factory
# ---------------------------------------------------------------------------

class DriverFactory(DjangoModelFactory):
    class Meta:
        model = 'drivers.Driver'

    user = factory.SubFactory(UserFactory)
    status = 'offline'
    vehicle_type = 'motorcycle'
    vehicle_plate = factory.Sequence(lambda n: f'ABC{n:03d}')
    license_number = factory.Sequence(lambda n: f'LIC{n:06d}')
    documents_verified = True


# ---------------------------------------------------------------------------
# Payment method factory
# ---------------------------------------------------------------------------

class PaymentMethodFactory(DjangoModelFactory):
    class Meta:
        model = 'payments.PaymentMethod'

    name = factory.Sequence(lambda n: f'Payment {n}')
    method_type = 'cod'
    is_active = True
    display_order = 0


# ---------------------------------------------------------------------------
# Platform setting factory
# ---------------------------------------------------------------------------

class PlatformSettingFactory(DjangoModelFactory):
    class Meta:
        model = 'settings_app.PlatformSetting'

    key = factory.Sequence(lambda n: f'setting_key_{n}')
    value = {'value': 'test'}
    description = 'Test setting'


# ---------------------------------------------------------------------------
# Notification factory
# ---------------------------------------------------------------------------

class NotificationFactory(DjangoModelFactory):
    class Meta:
        model = 'notifications.Notification'

    user = factory.SubFactory(UserFactory)
    title = 'Test Notification'
    title_ar = 'إشعار اختبار'
    body = 'This is a test notification.'
    body_ar = 'هذا إشعار اختبار.'
    type = 'system'
    is_read = False


# ---------------------------------------------------------------------------
# CMS factories
# ---------------------------------------------------------------------------

class BannerFactory(DjangoModelFactory):
    class Meta:
        model = 'cms.Banner'

    title = factory.Sequence(lambda n: f'Banner {n}')
    title_ar = factory.Sequence(lambda n: f'بانر {n}')
    image = factory.django.ImageField(color='blue')
    position = 'home_top'
    is_active = True
    display_order = 0


class StaticPageFactory(DjangoModelFactory):
    class Meta:
        model = 'cms.StaticPage'

    slug = factory.Sequence(lambda n: f'page-{n}')
    title = factory.Sequence(lambda n: f'Static Page {n}')
    title_ar = factory.Sequence(lambda n: f'صفحة ثابتة {n}')
    content = 'This is a test page content.'
    content_ar = 'هذا محتوى صفحة اختبار.'
    is_published = True


class FAQFactory(DjangoModelFactory):
    class Meta:
        model = 'cms.FAQ'

    question = factory.Sequence(lambda n: f'Question {n}?')
    question_ar = factory.Sequence(lambda n: f'سؤال {n}؟')
    answer = factory.Sequence(lambda n: f'Answer {n}.')
    answer_ar = factory.Sequence(lambda n: f'إجابة {n}.')
    is_active = True
    display_order = 0


class AnnouncementFactory(DjangoModelFactory):
    class Meta:
        model = 'cms.Announcement'

    title = factory.Sequence(lambda n: f'Announcement {n}')
    title_ar = factory.Sequence(lambda n: f'إعلان {n}')
    message = factory.Sequence(lambda n: f'Announcement message {n}.')
    message_ar = factory.Sequence(lambda n: f'رسالة الإعلان {n}.')
    announcement_type = 'info'
    target_audience = 'all'
    is_active = True
    valid_from = factory.LazyFunction(lambda: timezone.now() - timedelta(days=1))
    valid_until = factory.LazyFunction(lambda: timezone.now() + timedelta(days=30))


import datetime
