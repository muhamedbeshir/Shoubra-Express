import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driver_app/data/models/driver_model.dart';
import 'package:driver_app/data/models/earning_model.dart';
import 'package:driver_app/data/models/order_model.dart';
import 'package:driver_app/data/models/transaction_model.dart';
import 'package:driver_app/data/repositories/driver_repository.dart';
import 'package:driver_app/data/repositories/order_repository.dart';
import 'package:driver_app/data/repositories/payment_repository.dart';
import 'package:driver_app/features/home/driver_home_screen.dart';
import 'package:driver_app/providers/driver_provider.dart';
import 'package:driver_app/providers/order_provider.dart';

// ---------------------------------------------------------------------------
// Mock repositories (no external dependencies)
// ---------------------------------------------------------------------------

class FakeDriverRepository implements DriverRepository {
  @override
  Future<DriverModel> getProfile() async {
    return DriverModel(
      id: 1,
      name: 'محمد علي',
      phone: '01001234567',
      rating: 4.8,
      totalDeliveries: 125,
      isOnline: false,
    );
  }

  @override
  Future<void> goOnline() async {}

  @override
  Future<void> goOffline() async {}

  @override
  Future<void> updateLocation(double latitude, double longitude) async {}

  @override
  Future<DriverModel> updateProfile(Map<String, dynamic> data) async {
    return DriverModel(id: 1, name: 'محمد علي', phone: '01001234567');
  }

  @override
  Future<List<DriverModel>> getAvailableDrivers() async => [];
}

class FakePaymentRepository implements PaymentRepository {
  @override
  Future<EarningModel> getEarnings({String period = 'today'}) async {
    return EarningModel(amount: 0, period: period, deliveries: 0, hours: 24);
  }

  @override
  Future<WalletModel> getWallet() async {
    return WalletModel(balance: 0, pendingBalance: 0);
  }

  @override
  Future<List<TransactionModel>> getTransactions() async => [];

  @override
  Future<void> withdraw(double amount, {String? paymentMethod}) async {}
}

class FakeOrderRepository implements OrderRepository {
  @override
  Future<List<OrderModel>> getIncomingOrders() async => [];

  @override
  Future<List<OrderModel>> getOrders({String? status}) async => [];

  @override
  Future<OrderModel> getOrderDetails(int orderId) async {
    return OrderModel(
      id: orderId,
      orderNumber: '#$orderId',
      status: 'pending',
      storeName: '',
      customerName: '',
      customerPhone: '',
      customerAddress: '',
      items: [],
      total: 0,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<OrderModel> updateOrderStatus(int orderId, String status) async {
    return OrderModel(
      id: orderId,
      orderNumber: '#$orderId',
      status: status,
      storeName: '',
      customerName: '',
      customerPhone: '',
      customerAddress: '',
      items: [],
      total: 0,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<OrderModel> acceptOrder(int orderId) async {
    return updateOrderStatus(orderId, 'driver_assigned');
  }

  @override
  Future<OrderModel> pickupOrder(int orderId) async {
    return updateOrderStatus(orderId, 'picked_up');
  }

  @override
  Future<OrderModel> startDelivery(int orderId) async {
    return updateOrderStatus(orderId, 'in_transit');
  }

  @override
  Future<OrderModel> confirmDelivery(int orderId) async {
    return updateOrderStatus(orderId, 'delivered');
  }
}

// ---------------------------------------------------------------------------
// Test widget factory
// ---------------------------------------------------------------------------

Widget createHomeTestWidget() {
  return ProviderScope(
    overrides: [
      driverRepositoryProvider.overrideWithValue(FakeDriverRepository()),
      paymentRepositoryProvider.overrideWithValue(FakePaymentRepository()),
      orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
    ],
    child: const MaterialApp(
      home: DriverHomeScreen(),
    ),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  testWidgets('renders online toggle with offline state', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();

    expect(find.text('غير متصل'), findsWidgets);
  });

  testWidgets('renders header with avatar', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.byType(CircleAvatar), findsOneWidget);
  });

  testWidgets('renders stat cards', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('التقييم'), findsOneWidget);
    expect(find.text('طلبات مكتملة'), findsOneWidget);
    expect(find.text('ساعة التشغيل'), findsOneWidget);
  });

  testWidgets('renders orders section with empty state', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('الطلبات الواردة'), findsOneWidget);
    expect(find.text('لا توجد طلبات جديدة'), findsOneWidget);
  });

  testWidgets('renders bottom navigation', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الطلبات'), findsOneWidget);
    expect(find.text('الأرباح'), findsOneWidget);
    expect(find.text('الملف'), findsOneWidget);
  });

  testWidgets('renders notification and profile icons', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsWidgets);
  });

  testWidgets('shows default driver name in header', (WidgetTester tester) async {
    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text('محمد علي'), findsOneWidget);
  });
}
