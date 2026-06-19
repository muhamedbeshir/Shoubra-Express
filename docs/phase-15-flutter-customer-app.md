# Phase 15: Flutter Customer App

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 15 — Flutter Customer Application
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Architecture (Riverpod + GoRouter)](#2-architecture-riverpod--gorouter)
3. [Project Structure](#3-project-structure)
4. [Screen List & Navigation](#4-screen-list--navigation)
5. [State Management](#5-state-management)
6. [API Integration](#6-api-integration)
7. [RTL/Arabic Localization](#7-rtlarabic-localization)
8. [Maps Integration](#8-maps-integration)
9. [Push Notifications](#9-push-notifications)
10. [Build Configuration](#10-build-configuration)

---

## 1. Overview

The Flutter customer app is the primary user-facing mobile application. It provides a complete grocery shopping experience including browsing products, managing a cart, placing orders, tracking deliveries, and managing the user's profile.

**Tech Stack:**

| Component | Technology |
|-----------|-----------|
| Framework | Flutter 3.24.x |
| Language | Dart 3.5.x |
| State Management | Riverpod |
| Navigation | GoRouter |
| HTTP Client | Dio |
| Code Generation | freezed + json_serializable |
| Localization | flutter_localizations (AR/EN) |
| Maps | flutter_map (OSM) + google_maps_flutter |
| Notifications | firebase_messaging |
| Secure Storage | flutter_secure_storage |

---

## 2. Architecture (Riverpod + GoRouter)

### 2.1 Architecture Pattern

The app follows a **Clean Architecture** with 3 layers:

```
┌──────────────────────────────────────┐
│            Presentation              │
│  Screens / Widgets / Providers       │
├──────────────────────────────────────┤
│              Domain                  │
│  Models / Repositories (abstract)    │
├──────────────────────────────────────┤
│               Data                   │
│  API Services / Local Storage / DTOs │
└──────────────────────────────────────┘
```

### 2.2 Riverpod State Management

**Provider Types Used:**

| Provider Type | Usage | Example |
|---------------|-------|---------|
| `StateNotifierProvider` | Stateful logic | CartNotifier, AuthNotifier |
| `FutureProvider` | Async data fetching | ProductList, Categories |
| `StreamProvider` | Real-time data | Driver location stream |
| `Provider` | Dependencies | Dio client, Repository |
| `StateProvider` | Simple state | Selected tab, search query |
| `AutoDispose` | Cleanup | Product details, temp data |

**Example Provider Pattern:**

```dart
// cart_provider.dart
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(ref.read(cartRepositoryProvider));
});

class CartNotifier extends StateNotifier<CartState> {
  final CartRepository _repository;
  
  CartNotifier(this._repository) : super(CartState.initial());
  
  Future<void> addToCart(String productId, double quantity) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repository.addItem(productId, quantity);
      final cart = await _repository.getCart();
      state = CartState(cart: cart, isLoading: false, error: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
```

### 2.3 GoRouter Navigation

```dart
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.isAuthenticated;
      final isOnAuth = state.matchedLocation.startsWith('/auth');
      
      if (!isLoggedIn && !isOnAuth) return '/auth/login';
      if (isLoggedIn && isOnAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/categories', builder: (_, __) => const CategoriesScreen()),
          GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
      
      GoRoute(path: '/products/:id', builder: (_, state) => ProductScreen(id: state.pathParameters['id']!)),
      GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen()),
      GoRoute(path: '/orders/:id', builder: (_, state) => OrderDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: '/orders/:id/track', builder: (_, state) => OrderTrackingScreen(id: state.pathParameters['id']!)),
      GoRoute(path: '/wallet', builder: (_, __) => const WalletScreen()),
      GoRoute(path: '/coupons', builder: (_, __) => const CouponsScreen()),
      GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/addresses', builder: (_, __) => const AddressesScreen()),
      GoRoute(path: '/addresses/add', builder: (_, __) => const AddAddressScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),
    ],
  );
});
```

---

## 3. Project Structure

```
customer_app/lib/
├── main.dart
├── app.dart                    # MaterialApp.router setup
│
├── core/
│   ├── constants/
│   │   ├── api_constants.dart  # API URLs, endpoints
│   │   ├── app_colors.dart     # Color tokens from design system
│   │   ├── app_text_styles.dart
│   │   └── dimensions.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── arabic_theme.dart
│   ├── network/
│   │   ├── dio_client.dart     # Dio setup with interceptors
│   │   ├── api_interceptor.dart # Auth, retry, error handling
│   │   └── api_exceptions.dart
│   ├── storage/
│   │   ├── secure_storage.dart
│   │   └── local_storage.dart
│   └── utils/
│       ├── validators.dart
│       ├── formatters.dart
│       └── helpers.dart
│
├── features/
│   ├── auth/
│   │   ├── models/
│   │   │   ├── user.dart
│   │   │   └── auth_response.dart
│   │   ├── providers/
│   │   │   └── auth_provider.dart
│   │   ├── repositories/
│   │   │   └── auth_repository.dart
│   │   ├── screens/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   ├── otp_screen.dart
│   │   │   └── forgot_password_screen.dart
│   │   └── widgets/
│   │       └── auth_text_field.dart
│   │
│   ├── home/
│   │   ├── models/
│   │   ├── providers/
│   │   │   └── home_provider.dart
│   │   ├── screens/
│   │   │   └── home_screen.dart
│   │   └── widgets/
│   │       ├── banner_carousel.dart
│   │       ├── category_grid.dart
│   │       └── featured_products.dart
│   │
│   ├── products/
│   │   ├── models/
│   │   │   ├── product.dart
│   │   │   └── category.dart
│   │   ├── providers/
│   │   │   ├── product_provider.dart
│   │   │   └── category_provider.dart
│   │   ├── screens/
│   │   │   ├── product_screen.dart
│   │   │   ├── product_list_screen.dart
│   │   │   └── category_list_screen.dart
│   │   └── widgets/
│   │       ├── product_card.dart
│   │       ├── product_grid.dart
│   │       └── quantity_selector.dart
│   │
│   ├── cart/
│   │   ├── models/
│   │   │   └── cart.dart
│   │   ├── providers/
│   │   │   └── cart_provider.dart
│   │   ├── repositories/
│   │   │   └── cart_repository.dart
│   │   ├── screens/
│   │   │   └── cart_screen.dart
│   │   └── widgets/
│   │       ├── cart_item_card.dart
│   │       └── cart_summary.dart
│   │
│   ├── orders/
│   │   ├── models/
│   │   │   └── order.dart
│   │   ├── providers/
│   │   │   └── order_provider.dart
│   │   ├── screens/
│   │   │   ├── checkout_screen.dart
│   │   │   ├── order_list_screen.dart
│   │   │   ├── order_detail_screen.dart
│   │   │   └── order_tracking_screen.dart
│   │   └── widgets/
│   │       └── order_status_timeline.dart
│   │
│   ├── wallet/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── screens/
│   │   │   └── wallet_screen.dart
│   │   └── widgets/
│   │
│   ├── profile/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── screens/
│   │   │   └── profile_screen.dart
│   │   └── widgets/
│   │
│   └── address/
│       ├── models/
│       ├── providers/
│       ├── screens/
│       │   ├── address_list_screen.dart
│       │   └── add_address_screen.dart
│       └── widgets/
│           └── address_picker.dart
│
└── shared/
    ├── widgets/
    │   ├── app_bar.dart
    │   ├── loading_indicator.dart
    │   ├── error_widget.dart
    │   ├── empty_state.dart
    │   └── custom_button.dart
    └── extensions/
        ├── context_extensions.dart
        └── string_extensions.dart
```

---

## 4. Screen List & Navigation

### 4.1 Screen Flow

```
Splash → Onboarding → Auth (Login / Register / Forgot Password)
                        ↓
                    Main Shell
              ┌───────┼───────┐
              │       │       │
           Home   Categories Cart  Profile
              │               │       │
              ├─── Products   │       ├── Orders
              │    │          │       ├── Wallet
              │    │          │       ├── Coupons
              │    └─ Product │       ├── Favorites
              │       Detail  │       ├── Addresses
              │         │     │       ├── Notifications
              │         │     │       └── Settings
              │         │     │
              └─── Checkout──┘
                     │
                  Order → Track
```

### 4.2 Screen List

| Screen | Route | Purpose |
|--------|-------|---------|
| Splash | `/splash` | App initialization, auto-login |
| Onboarding | `/onboarding` | First-time user intro slides |
| Login | `/auth/login` | Email/password login |
| Register | `/auth/register` | New user registration |
| OTP Verify | `/auth/otp` | Phone verification |
| Forgot Password | `/auth/forgot-password` | Password reset |
| Home | `/home` | Main feed with banners, categories |
| Categories | `/categories` | Category tree |
| Product List | `/categories/:id` | Products in category |
| Product Detail | `/products/:id` | Product info, add to cart |
| Cart | `/cart` | Shopping cart with checkout |
| Checkout | `/checkout` | Address, payment, order summary |
| Orders | `/orders` | Order history |
| Order Detail | `/orders/:id` | Order details |
| Order Tracking | `/orders/:id/track` | Live driver tracking |
| Wallet | `/wallet` | Balance, transactions |
| Coupons | `/coupons` | Available coupons |
| Favorites | `/favorites` | Wishlist |
| Notifications | `/notifications` | In-app notifications |
| Addresses | `/addresses` | Saved addresses |
| Add Address | `/addresses/add` | New address with map |
| Profile | `/profile` | User profile |
| Settings | `/settings` | App settings (language, theme) |
| Support | `/support` | Contact, FAQ |

---

## 5. State Management

### 5.1 Provider Architecture

```
App Level (auth, cart count, locale)
    ↓
Feature Level (product list, order list)
    ↓
Screen Level (search query, selected filter)
    ↓
Widget Level (animation state, form fields)
```

### 5.2 Key Providers

```dart
// Auth Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

// Cart Provider  
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(ref.read(cartRepositoryProvider));
});

// Product Providers
final productProvider = FutureProvider.family<Product, String>((ref, id) {
  return ref.read(productRepositoryProvider).getProduct(id);
});

final productListProvider = FutureProvider.family<List<Product>, ProductFilter>((ref, filter) {
  return ref.read(productRepositoryProvider).getProducts(filter);
});

// Cart count (derived state)
final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).items.fold(0, (sum, item) => sum + item.quantity);
});
```

---

## 6. API Integration

### 6.1 Dio Client Setup

```dart
class DioClient {
  late final Dio _dio;
  
  DioClient() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));
    
    _dio.interceptors.addAll([
      AuthInterceptor(),
      RetryInterceptor(),
      LogInterceptor(requestBody: true, responseBody: true),
    ]);
  }
  
  Future<Response> get(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);
      
  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);
      
  Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);
      
  Future<Response> delete(String path) => _dio.delete(path);
}
```

### 6.2 Auth Interceptor

```dart
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = SecureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry original request
        final retryResponse = await _retry(err.requestOptions);
        handler.resolve(retryResponse);
      } else {
        // Redirect to login
        GoRouter.of(err.requestOptions.context!).go('/auth/login');
      }
    }
    handler.next(err);
  }
}
```

---

## 7. RTL/Arabic Localization

### 7.1 Setup

```dart
// app.dart
MaterialApp.router(
  routerConfig: router,
  locale: Locale('ar', 'EG'),
  supportedLocales: [
    Locale('ar', 'EG'),
    Locale('en', 'US'),
  ],
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  localeResolutionCallback: (locale, supportedLocales) {
    if (locale?.languageCode == 'en') return locale;
    return const Locale('ar', 'EG'); // Default Arabic
  },
);
```

### 7.2 ARB Files

```
lib/core/l10n/
├── app_ar.arb    # Arabic translations
└── app_en.arb    # English translations
```

### 7.3 Usage

```dart
// In widgets
Text(AppLocalizations.of(context)!.welcomeMessage);
Text(AppLocalizations.of(context)!.addToCart);

// Generated helpers
AppLocalizations.of(context)!.orderNumber('SE-12345');
```

---

## 8. Maps Integration

### 8.1 Provider Selection

```dart
// Dynamic maps provider based on platform setting
class MapsService {
  static Widget buildMap({
    required LatLng center,
    required Set<Marker> markers,
    double zoom = 15,
  }) {
    if (PlatformSetting.isGoogleMaps) {
      return GoogleMap(
        initialCameraPosition: CameraPosition(target: center, zoom: zoom),
        markers: markers,
      );
    } else {
      return FlutterMap(
        options: MapOptions(center: center, zoom: zoom),
        children: [
          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
          MarkerLayer(markers: markers),
        ],
      );
    }
  }
}
```

### 8.2 Location Features

- **Address selection**: Map picker for new address
- **Order tracking**: Real-time driver location
- **Store locator**: Nearby stores
- **Delivery check**: Verify address is in service area

---

## 9. Push Notifications

### 9.1 Firebase Setup

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Request permissions
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission(
    alert: true, badge: true, sound: true,
  );
  
  // Get token
  final token = await messaging.getToken();
  
  // Register with backend
  await NotificationService.registerDevice(token, 'android');
  
  // Handle foreground messages
  FirebaseMessaging.onMessage.listen(_handleMessage);
  
  // Handle notification taps
  FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);
}
```

### 9.2 Notification Routing

```dart
void _handleNotificationTap(RemoteMessage message) {
  final data = message.data;
  final type = data['type'];
  final id = data['id'];
  
  switch (type) {
    case 'order':
      context.go('/orders/$id');
      break;
    case 'order_tracking':
      context.go('/orders/$id/track');
      break;
    case 'promotion':
      // Show promotion screen
      break;
    case 'wallet':
      context.go('/wallet');
      break;
  }
}
```

---

## 10. Build Configuration

### 10.1 Flavors

```yaml
# pubspec.yaml
flutter:
  assets:
    - lib/core/l10n/

flutter_intl:
  enabled: true
  
flavor:
  dev:
    app_name: "Shoubra Express Dev"
    bundle_id: "com.shoubra.express.dev"
  prod:
    app_name: "شوبرا إكسبرس"
    bundle_id: "com.shoubra.express"
```

### 10.2 Build Commands

```bash
# Development
flutter run --flavor dev -t lib/main_dev.dart

# Release (Android)
flutter build apk --flavor prod -t lib/main.dart --release
flutter build appbundle --flavor prod -t lib/main.dart --release

# Release (iOS)
flutter build ios --flavor prod -t lib/main.dart --release

# Code generation
dart run build_runner build --delete-conflicting-outputs

# Localization
flutter gen-l10n
```

---

## Related Documents

- [Phase 1: Technical Analysis](/docs/phase-1-technical-analysis.md)
- [Phase 5: Design System](/docs/phase-5-design-system.md)
- [Phase 16: Flutter Driver App](/docs/phase-16-flutter-driver-app.md)
- [Phase 12: Notifications](/docs/phase-12-notifications.md)
