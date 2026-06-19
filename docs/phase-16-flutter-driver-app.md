# Phase 16: Flutter Driver App

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 16 — Flutter Driver Application
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Architecture Overview](#2-architecture-overview)
3. [Screen List & Navigation](#3-screen-list--navigation)
4. [Background Location Service](#4-background-location-service)
5. [Online/Offline Workflow](#5-onlineoffline-workflow)
6. [Order Acceptance Flow](#6-order-acceptance-flow)
7. [Earnings & Wallet](#7-earnings--wallet)
8. [Map & Navigation Features](#8-map--navigation-features)

---

## 1. Overview

The Flutter driver app enables delivery personnel to manage their deliveries, navigate to stores and customers, track earnings, and maintain their availability. It shares the same architecture patterns as the customer app but with a driver-specific workflow.

**Tech Stack:**

| Component | Technology |
|-----------|-----------|
| State Management | Riverpod |
| Navigation | GoRouter |
| Background Services | flutter_background_service |
| Location | location + geolocator |
| Maps | flutter_map / google_maps_flutter |
| Notifications | firebase_messaging |
| HTTP Client | Dio |

---

## 2. Architecture Overview

### 2.1 Same Clean Architecture as Customer App

```
driver_app/lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── network/
│   ├── storage/
│   └── utils/
│
├── features/
│   ├── auth/           # Same as customer app
│   ├── home/           # Driver dashboard
│   ├── orders/         # Active deliveries
│   ├── navigation/     # Turn-by-turn navigation
│   ├── earnings/       # Earnings & wallet
│   ├── profile/        # Driver profile & documents
│   └── settings/       # App settings
│
├── services/           # Background services
│   ├── location_service.dart
│   ├── notification_service.dart
│   └── driver_status_service.dart
│
└── shared/widgets/
```

### 2.2 Key Differences from Customer App

| Aspect | Customer App | Driver App |
|--------|-------------|------------|
| Primary Action | Browse & Order | Accept & Deliver |
| Background Service | None | Location tracking |
| Maps | Address picker | Turn-by-turn navigation |
| Notifications | Order updates | New delivery alerts |
| Audio | None | New order sound |

---

## 3. Screen List & Navigation

### 3.1 Screen Flow

```
Splash → Auth → Dashboard
                  ↓
        ┌────────┼────────┐
        │        │        │
    Available  Active   Profile
     Orders   Deliveries  │
        │        │        ├── Earnings
        │        │        ├── Wallet
        └─── Order ───────┘
             Detail
               │
          Navigation
           (Map View)
```

### 3.2 Screen List

| Screen | Route | Purpose |
|--------|-------|---------|
| Splash | `/splash` | Init, auto-login |
| Login | `/auth/login` | Driver login |
| Dashboard | `/dashboard` | Main hub with stats |
| Available Orders | `/orders/available` | Orders ready for pickup |
| Active Delivery | `/orders/active` | Current delivery |
| Order Detail | `/orders/:id` | Items, customer info |
| Navigation | `/orders/:id/navigate` | Turn-by-turn to store/customer |
| Delivery Complete | `/orders/:id/complete` | Confirm delivery |
| Earnings | `/earnings` | Shift earnings breakdown |
| Wallet | `/wallet` | Balance & withdrawals |
| Performance | `/performance` | Stats & metrics |
| Profile | `/profile` | Personal info |
| Documents | `/profile/documents` | License, ID upload |
| Settings | `/settings` | App config |

### 3.3 Navigation Shell

```dart
class DriverShell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,  // GoRouter ShellRoute child
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.delivery_dining), label: 'Deliveries'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
```

---

## 4. Background Location Service

### 4.1 Service Setup

```dart
class LocationService {
  static Future<void> startBackgroundService() async {
    final service = FlutterBackgroundService();
    
    await service.configure(
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
      androidConfiguration: AndroidConfiguration(
        autoStart: true,
        onStart: onStart,
        isForegroundMode: true,
        notificationChannelId: 'location_channel',
        initialNotificationTitle: 'Shoubra Express',
        initialNotificationContent: 'Delivery tracking active',
        foregroundServiceNotificationId: 888,
      ),
    );
    
    service.startService();
  }
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  final location = Location();
  
  location.onLocationChanged.listen((event) {
    if (event.latitude != null && event.longitude != null) {
      // Send to backend
      DriverApi.updateLocation(
        latitude: event.latitude!,
        longitude: event.longitude!,
      );
      
      // Update notification
      service.setNotificationInfo(
        title: 'Shoubra Express',
        content: 'Location updated: ${event.latitude!.toStringAsFixed(4)}, ${event.longitude!.toStringAsFixed(4)}',
      );
    }
  });
}
```

### 4.2 Location Update Frequency

| Driver State | Frequency | Purpose |
|-------------|-----------|---------|
| Online, no delivery | Every 30s | Show availability |
| Active delivery | Every 5s | Customer tracking |
| Offline | Stopped | Battery saving |

---

## 5. Online/Offline Workflow

### 5.1 State Machine

```
              ┌──────────┐
              │  Offline │
              └────┬─────┘
                   │ Go Online
                   ▼
              ┌──────────┐
              │  Online  │
              │ Available│
              └────┬─────┘
                   │ Order assigned
                   ▼
              ┌──────────┐
              │  Busy    │
              │ Delivery │
              └────┬─────┘
                   │ Delivery complete
                   ▼
              ┌──────────┐
              │  Online  │
              │ Available│
              └──────────┘
```

### 5.2 Toggle Implementation

```dart
class DriverStatusProvider extends StateNotifier<DriverStatus> {
  DriverStatusProvider() : super(DriverStatus.offline());
  
  Future<void> goOnline() async {
    state = DriverStatus.loading();
    try {
      await DriverApi.goOnline();
      await LocationService.startBackgroundService();
      state = DriverStatus.online(available: true);
    } catch (e) {
      state = DriverStatus.error(e.toString());
    }
  }
  
  Future<void> goOffline() async {
    await DriverApi.goOffline();
    await LocationService.stopBackgroundService();
    state = DriverStatus.offline();
  }
}
```

---

## 6. Order Acceptance Workflow

### 6.1 New Order Alert

```dart
// Handle FCM new order notification
Future<void> handleNewOrderNotification(RemoteMessage message) async {
  final orderId = message.data['order_id'];
  final distance = message.data['distance'];
  final fee = message.data['delivery_fee'];
  
  // Show local notification with sound
  await _showLocalNotification(
    title: 'New Delivery Available!',
    body: 'Order #$orderId - $distance km - EGP $fee',
    channelId: 'new_order_channel',
    sound: 'new_order_sound.mp3',
  );
  
  // Update UI
  state = DriverState.newOrderAvailable(Order(id: orderId));
}

Future<void> acceptOrder(String orderId) async {
  try {
    await DriverApi.acceptOrder(orderId);
    state = DriverState.deliveryActive(orderId);
    
    // Navigate to order detail
    GoRouter.of(context).go('/orders/$orderId');
  } catch (e) {
    state = DriverState.error(e.toString());
  }
}
```

### 6.2 Acceptance Timer

```dart
class OrderTimer extends StatefulWidget {
  final int seconds; // 60 seconds
  final VoidCallback onTimeout;
  
  @override
  State<OrderTimer> createState() => _OrderTimerState();
}

class _OrderTimerState extends State<OrderTimer> {
  late Timer _timer;
  int _remaining;
  
  @override
  void initState() {
    _remaining = widget.seconds;
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() => _remaining--);
      if (_remaining <= 0) {
        _timer.cancel();
        widget.onTimeout();
      }
    });
    super.initState();
  }
}
```

### 6.3 Delivery Flow Steps

1. Receive notification → Show "New Order" screen
2. View order details (items, store location, customer location)
3. Accept → Navigate to store
4. Arrive at store → Mark as "Picked Up"
5. Navigate to customer
6. Arrive at customer → Mark as "Delivered"
7. Collect payment (if COD)
8. Rate customer (optional)
9. Back to Available

---

## 7. Earnings & Wallet

### 7.1 Earnings Screen

```dart
class EarningsProvider extends StateNotifier<EarningsState> {
  EarningsProvider() : super(EarningsState.initial());
  
  Future<void> loadEarnings() async {
    state = EarningsState.loading();
    try {
      final summary = await DriverApi.getEarningsSummary();
      final history = await DriverApi.getEarningsHistory();
      state = EarningsState(
        today: summary['today'],
        week: summary['this_week'],
        month: summary['this_month'],
        history: history,
      );
    } catch (e) {
      state = EarningsState.error(e.toString());
    }
  }
}
```

### 7.2 Earnings UI

```
┌──────────────────────────────────┐
│         Earnings Summary         │
├──────────────────────────────────┤
│  Today                          │
│  Deliveries:  8        EGP 160  │
│  Tips:               EGP 35     │
│  Total:              EGP 195    │
├──────────────────────────────────┤
│  This Week                      │
│  45 deliveries · EGP 1,080      │
├──────────────────────────────────┤
│  This Month                     │
│  180 deliveries · EGP 4,320     │
├──────────────────────────────────┤
│  Recent Transactions            │
│  ┌────────────────────────────┐ │
│  │ Delivery #SE-20260619-01  │ │
│  │ 18:30 · +EGP 20.00       │ │
│  ├────────────────────────────┤ │
│  │ Tip #SE-20260619-01       │ │
│  │ 18:35 · +EGP 10.00       │ │
│  └────────────────────────────┘ │
└──────────────────────────────────┘
```

---

## 8. Map & Navigation Features

### 8.1 Route Display

```dart
class DeliveryMap extends StatelessWidget {
  final LatLng storeLocation;
  final LatLng customerLocation;
  final LatLng? driverLocation;
  
  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        center: _calculateCenter(),
        zoom: 14,
      ),
      children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
        PolylineLayer(polylines: [
          Polyline(
            points: [storeLocation, customerLocation],
            color: Colors.blue,
            strokeWidth: 3,
          ),
        ]),
        MarkerLayer(markers: [
          Marker(point: storeLocation, builder: (_) => Icon(Icons.store, color: Colors.green)),
          Marker(point: customerLocation, builder: (_) => Icon(Icons.home, color: Colors.red)),
          if (driverLocation != null)
            Marker(point: driverLocation!, builder: (_) => Icon(Icons.directions_bike, color: Colors.blue)),
        ]),
      ],
    );
  }
}
```

### 8.2 Navigation Launch

```dart
Future<void> openNavigation(double lat, double lng, String label) async {
  final uri = Uri.parse('google.navigation:q=$lat,$lng&label=$label');
  
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    // Fallback to Apple Maps or Waze
    final fallback = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    await launchUrl(fallback, mode: LaunchMode.externalApplication);
  }
}
```

### 8.3 Arrival Confirmation

```dart
class ArrivalDetector {
  static Future<bool> hasArrived({
    required double targetLat,
    required double targetLng,
    double thresholdMeters = 100,
  }) async {
    final position = await Geolocator.getCurrentPosition();
    final distance = Geolocator.distanceBetween(
      position.latitude, position.longitude,
      targetLat, targetLng,
    );
    return distance <= thresholdMeters;
  }
}
```

---

## Related Documents

- [Phase 9: Orders System](/docs/phase-9-orders-system.md)
- [Phase 11: Driver System](/docs/phase-11-driver-system.md)
- [Phase 12: Notifications](/docs/phase-12-notifications.md)
- [Phase 15: Flutter Customer App](/docs/phase-15-flutter-customer-app.md)
