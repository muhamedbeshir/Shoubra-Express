# Phase 17: Testing

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 17 — Testing Strategy
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Backend Testing Strategy](#2-backend-testing-strategy)
3. [Unit Tests](#3-unit-tests)
4. [Integration Tests](#4-integration-tests)
5. [Flutter Testing](#5-flutter-testing)
6. [Test Coverage Targets](#6-test-coverage-targets)
7. [CI Pipeline for Tests](#7-ci-pipeline-for-tests)
8. [Factory Boy Fixtures](#8-factory-boy-fixtures)

---

## 1. Overview

Testing is organized in two tracks — **backend** (pytest + pytest-django) and **Flutter** (flutter_test + integration_test). Both tracks run in CI with coverage thresholds.

### Testing Principles

- **TDD where possible**: Write tests before implementation for core business logic
- **Test public APIs**: Test services, selectors, and API endpoints (not internal helpers)
- **Isolate tests**: Each test should be independent and idempotent
- **Realistic fixtures**: Use Factory Boy for reproducible test data
- **CI gating**: Coverage below 80% fails the build

---

## 2. Backend Testing Strategy

### 2.1 Test Framework

| Tool | Purpose |
|------|---------|
| pytest | Test runner |
| pytest-django | Django integration |
| pytest-cov | Coverage reporting |
| factory-boy | Test data fixtures |
| faker | Realistic test data |
| pytest-xdist | Parallel execution |

### 2.2 Test Configuration

```ini
# pytest.ini
[pytest]
DJANGO_SETTINGS_MODULE = config.settings.test
python_files = tests.py test_*.py *_tests.py
testpaths = apps/
addopts = --reuse-db --nomigrations --cov=apps --cov-report=term-missing
```

### 2.3 Test Organization per App

```
apps/orders/tests/
├── __init__.py
├── conftest.py          # Fixtures for this app
├── test_models.py       # Model tests
├── test_services.py     # Business logic tests
├── test_selectors.py    # Query tests
├── test_serializers.py  # Serialization/validation
├── test_api.py          # API endpoint tests
└── factories.py         # Factory definitions
```

### 2.4 Test Types

| Type | What It Tests | Speed | Frequency |
|------|--------------|-------|-----------|
| Model | Validation, properties, methods | Fast | Every commit |
| Service | Business logic, state changes | Fast | Every commit |
| Selector | Query correctness, filtering | Fast | Every commit |
| Serializer | Input validation, output format | Fast | Every commit |
| API | Endpoint behavior, permissions | Medium | Every commit |
| Integration | Cross-app workflows | Slow | Before merge |

---

## 3. Unit Tests

### 3.1 Service Tests

```python
# apps/orders/tests/test_services.py
import pytest
from decimal import Decimal
from apps.orders.services import create_order_from_cart

pytestmark = pytest.mark.django_db

class TestCreateOrderFromCart:
    def test_successful_order_creation(self, cart_with_items, user, address):
        """Test creating an order from a valid cart"""
        order = create_order_from_cart(
            user=user,
            cart_id=cart_with_items.id,
            address_id=address.id,
            payment_method_id=payment_method.id,
        )
        
        assert order.status == 'pending'
        assert order.user == user
        assert order.store == cart_with_items.store
        assert order.items.count() == cart_with_items.items.count()
        assert order.total_amount > 0
    
    def test_empty_cart_raises_error(self, empty_cart, user, address):
        """Test that empty cart raises validation error"""
        with pytest.raises(ValidationError, match="Cart is empty"):
            create_order_from_cart(
                user=user,
                cart_id=empty_cart.id,
                address_id=address.id,
                payment_method_id=payment_method.id,
            )
    
    def test_insufficient_stock_raises_error(self, cart_with_unavailable_product, user, address):
        """Test that insufficient stock raises appropriate error"""
        with pytest.raises(ValidationError) as exc:
            create_order_from_cart(
                user=user,
                cart_id=cart_with_unavailable_product.id,
                address_id=address.id,
                payment_method_id=payment_method.id,
            )
        assert 'stock' in str(exc.value).lower()
    
    def test_cart_deactivated_after_order(self, cart_with_items, user, address):
        """Test that cart is deactivated after successful order"""
        order = create_order_from_cart(
            user=user,
            cart_id=cart_with_items.id,
            address_id=address.id,
            payment_method_id=payment_method.id,
        )
        
        cart_with_items.refresh_from_db()
        assert cart_with_items.is_active == False
    
    def test_order_number_format(self, cart_with_items, user, address):
        """Test order number follows expected format"""
        order = create_order_from_cart(
            user=user,
            cart_id=cart_with_items.id,
            address_id=address.id,
            payment_method_id=payment_method.id,
        )
        
        assert order.order_number.startswith('SE-')
        assert len(order.order_number) > 10
```

### 3.2 Model Tests

```python
# apps/orders/tests/test_models.py
class TestOrderModel:
    def test_order_str(self, order):
        assert str(order) == f"Order {order.order_number}"
    
    def test_order_status_default(self, order):
        assert order.status == 'pending'
    
    def test_cancellation_marks_terminal(self, order):
        order.status = 'cancelled'
        order.save()
        assert order.status == 'cancelled'

class TestProductModel:
    def test_discount_calculation(self, product_with_sale):
        assert product_with_sale.is_on_sale == True
        assert product_with_sale.discount_percentage > 0
    
    def test_no_discount_when_equal(self, product):
        product.compare_at_price = product.price
        assert product.discount_percentage == 0
        assert product.is_on_sale == False
```

### 3.3 Selector Tests

```python
# apps/orders/tests/test_selectors.py
class TestOrderQueries:
    def test_get_store_orders_filters_by_store(self, order, another_store_order):
        orders = get_store_orders(store_id=order.store_id)
        assert order in orders
        assert another_store_order not in orders
    
    def test_get_store_orders_filters_by_status(self, order):
        order.status = 'delivered'
        order.save()
        
        pending_orders = get_store_orders(store_id=order.store_id, status='pending')
        assert order not in pending_orders
        
        delivered_orders = get_store_orders(store_id=order.store_id, status='delivered')
        assert order in delivered_orders
```

---

## 4. Integration Tests

### 4.1 API Endpoint Tests

```python
# apps/orders/tests/test_api.py
from rest_framework import status

class TestOrderAPI:
    endpoint = '/api/v1/orders/'
    
    def test_list_orders_authenticated(self, api_client, user, order):
        api_client.force_authenticate(user=user)
        response = api_client.get(self.endpoint)
        
        assert response.status_code == status.HTTP_200_OK
        assert response.data['success'] == True
        assert len(response.data['data']) > 0
    
    def test_list_orders_unauthenticated(self, api_client):
        response = api_client.get(self.endpoint)
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_create_order(self, api_client, user, cart_with_items, address):
        api_client.force_authenticate(user=user)
        response = api_client.post(self.endpoint, {
            'cart_id': cart_with_items.id,
            'address_id': address.id,
            'payment_method_id': payment_method.id,
        })
        
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['data']['status'] == 'pending'
    
    def test_create_order_permission_denied_for_driver(self, api_client, driver_user, cart_with_items, address):
        """Test that drivers cannot create orders"""
        api_client.force_authenticate(user=driver_user)
        response = api_client.post(self.endpoint, {
            'cart_id': cart_with_items.id,
            'address_id': address.id,
            'payment_method_id': payment_method.id,
        })
        
        assert response.status_code == status.HTTP_403_FORBIDDEN
    
    def test_order_status_transition_invalid(self, api_client, admin_user, order):
        api_client.force_authenticate(user=admin_user)
        # Can't go directly from pending to delivered
        response = api_client.post(f'{self.endpoint}{order.id}/status/', {
            'status': 'delivered'
        })
        
        assert response.status_code == status.HTTP_400_BAD_REQUEST
```

### 4.2 Authentication Flow Test

```python
class TestAuthFlow:
    def test_full_registration_login_flow(self, api_client):
        # Register
        reg_response = api_client.post('/api/v1/auth/register/', {
            'email': 'newuser@test.com',
            'phone': '+201234567890',
            'username': 'newuser',
            'password': 'SecurePass123!',
            'first_name': 'Test',
            'last_name': 'User',
        })
        assert reg_response.status_code == 201
        
        # Login
        login_response = api_client.post('/api/v1/auth/login/', {
            'email': 'newuser@test.com',
            'password': 'SecurePass123!',
        })
        assert login_response.status_code == 200
        assert 'access' in login_response.data['data']
        
        # Access protected endpoint
        token = login_response.data['data']['access']
        api_client.credentials(HTTP_AUTHORIZATION=f'Bearer {token}')
        me_response = api_client.get('/api/v1/auth/me/')
        assert me_response.status_code == 200
```

---

## 5. Flutter Testing

### 5.1 Unit Tests

```dart
// test/features/auth/providers/auth_provider_test.dart
void main() {
  late AuthNotifier authNotifier;
  late MockAuthRepository mockRepo;
  
  setUp(() {
    mockRepo = MockAuthRepository();
    authNotifier = AuthNotifier(mockRepo);
  });
  
  group('AuthNotifier', () {
    test('initial state is unauthenticated', () {
      expect(authNotifier.state, AuthState.unauthenticated());
    });
    
    test('login success updates state to authenticated', () async {
      when(() => mockRepo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      )).thenAnswer((_) async => AuthResponse(token: 'test_token', user: User(...)));
      
      await authNotifier.login('test@test.com', 'password');
      
      expect(authNotifier.state, isA<AuthStateAuthenticated>());
    });
    
    test('login failure keeps unauthenticated state', () async {
      when(() => mockRepo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      )).thenThrow(ApiException('Invalid credentials'));
      
      await authNotifier.login('test@test.com', 'wrong');
      
      expect(authNotifier.state, isA<AuthStateUnauthenticated>());
      expect(authNotifier.state.error, isNotNull);
    });
  });
}
```

### 5.2 Widget Tests

```dart
// test/features/products/widgets/product_card_test.dart
void main() {
  testWidgets('ProductCard displays product info', (tester) async {
    final product = Product(
      id: '1',
      name: 'Fresh Tomato',
      price: 25.0,
      imageUrl: 'https://example.com/tomato.jpg',
    );
    
    await tester.pumpWidget(
      MaterialApp(
        home: ProductCard(product: product, onAddToCart: () {}),
      ),
    );
    
    expect(find.text('Fresh Tomato'), findsOneWidget);
    expect(find.text('EGP 25.00'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
  
  testWidgets('ProductCard shows sale badge when on sale', (tester) async {
    final product = Product(
      id: '1',
      name: 'Fresh Tomato',
      price: 25.0,
      compareAtPrice: 30.0,
    );
    
    await tester.pumpWidget(
      MaterialApp(
        home: ProductCard(product: product, onAddToCart: () {}),
      ),
    );
    
    expect(find.text('17% OFF'), findsOneWidget);
  });
}
```

### 5.3 Integration Tests

```dart
// integration_test/app_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('end-to-end test', () {
    testWidgets('complete order flow', (tester) async {
      await tester.pumpWidget(ShoubraExpressApp());
      await tester.pumpAndSettle();
      
      // Login
      await tester.enterText(find.byKey(Key('email-field')), 'test@test.com');
      await tester.enterText(find.byKey(Key('password-field')), 'password');
      await tester.tap(find.byKey(Key('login-button')));
      await tester.pumpAndSettle();
      
      // Wait for home screen
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // Should see store name
      expect(find.text('Shoubra Main Store'), findsOneWidget);
    });
  });
}
```

---

## 6. Test Coverage Targets

### 6.1 Backend Coverage

```
Stmts   Miss  Cover
───────────────────────
apps/accounts/     85%
apps/stores/       80%
apps/products/     85%
apps/cart/         90%
apps/orders/       85%
apps/payments/     80%
apps/drivers/      80%
apps/notifications/ 75%
apps/coupons/      80%
apps/addresses/    85%
apps/cms/          75%
apps/settings_app/ 80%
apps/audit/        85%
───────────────────────
TOTAL             82%
```

### 6.2 Flutter Coverage

| Layer | Target |
|-------|--------|
| Providers (state) | 90% |
| Services (API) | 85% |
| Utils/Helpers | 90% |
| Widgets | 70% |
| Screens | 60% |
| **Overall** | **80%** |

### 6.3 Run Commands

```bash
# Backend - all tests
cd backend && pytest --cov=apps

# Backend - specific app
cd backend && pytest apps/orders/tests/ --cov=apps.orders

# Backend - parallel
cd backend && pytest -n auto --cov=apps

# Flutter - unit/widget tests
cd customer_app && flutter test --coverage

# Flutter - integration tests
cd customer_app && flutter test integration_test/

# Flutter - coverage report
cd customer_app && genhtml coverage/lcov.info -o coverage/html
```

---

## 7. CI Pipeline for Tests

### 7.1 GitHub Actions

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  backend:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16-alpine
        env:
          POSTGRES_DB: shoubra_test
          POSTGRES_USER: shoubra
          POSTGRES_PASSWORD: shoubra
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - run: pip install -r backend/requirements/dev.in
      - run: cd backend && pytest --cov=apps --cov-report=xml
      - uses: codecov/codecov-action@v4
  
  flutter:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.24.x'
      - run: cd customer_app && flutter pub get
      - run: cd customer_app && flutter analyze
      - run: cd customer_app && flutter test --coverage
```

---

## 8. Factory Boy Fixtures

### 8.1 Factory Definitions

```python
# apps/accounts/tests/factories.py
import factory
from django.contrib.auth import get_user_model

User = get_user_model()

class UserFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = User
    
    email = factory.Sequence(lambda n: f'user{n}@example.com')
    username = factory.Sequence(lambda n: f'user{n}')
    phone = factory.Sequence(lambda n: f'+2010{n:08d}')
    password = factory.PostGenerationMethodCall('set_password', 'testpass123')
    role = 'customer'
    is_verified = True

class AdminFactory(UserFactory):
    role = 'admin'
    is_staff = True
    is_superuser = True

class StoreFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = 'stores.Store'
    
    name = factory.Sequence(lambda n: f'Store {n}')
    name_ar = factory.Sequence(lambda n: f'متجر {n}')
    phone = '+201000000001'
    address = 'Shoubra El Kheima, Cairo'
    opening_time = datetime.time(8, 0)
    closing_time = datetime.time(23, 0)
    is_active = True

class ProductFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = 'products.Product'
    
    store = factory.SubFactory(StoreFactory)
    name = factory.Sequence(lambda n: f'Product {n}')
    sku = factory.Sequence(lambda n: f'SKU-{n:05d}')
    price = factory.Faker('random_number', digits=2)
    unit_type = 'piece'

class OrderFactory(factory.django.DjangoModelFactory):
    class Meta:
        model = 'orders.Order'
    
    user = factory.SubFactory(UserFactory)
    store = factory.SubFactory(StoreFactory)
    status = 'pending'
    subtotal = 100.00
    delivery_fee = 10.00
    total_amount = 110.00
```

### 8.2 Fixture Usage

```python
# apps/orders/tests/conftest.py
import pytest
from apps.accounts.tests.factories import UserFactory, AdminFactory
from apps.stores.tests.factories import StoreFactory
from apps.products.tests.factories import ProductFactory

@pytest.fixture
def user():
    return UserFactory()

@pytest.fixture
def admin_user():
    return AdminFactory()

@pytest.fixture
def store():
    return StoreFactory()

@pytest.fixture
def product(store):
    return ProductFactory(store=store)

@pytest.fixture
def cart_with_items(user, store, product):
    cart = Cart.objects.create(user=user, store=store)
    CartItem.objects.create(
        cart=cart,
        product=product,
        quantity=2,
        unit_price=product.price,
        total_price=product.price * 2,
    )
    return cart
```

---

## Related Documents

- [Phase 4: Backend Foundation](/docs/phase-4-backend-foundation.md)
- [Phase 18: Optimization](/docs/phase-18-optimization.md)
- [Phase 19: Deployment](/docs/phase-19-deployment.md)
