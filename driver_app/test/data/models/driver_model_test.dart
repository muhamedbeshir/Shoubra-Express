import 'package:flutter_test/flutter_test.dart';
import 'package:driver_app/data/models/driver_model.dart';
import 'package:driver_app/data/models/order_model.dart';
import 'package:driver_app/data/models/earning_model.dart';

void main() {
  group('DriverModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'name': 'محمد علي',
        'phone': '01001234567',
        'email': 'mohamed@example.com',
        'photo_url': 'https://example.com/photo.jpg',
        'vehicle_type': 'دراجة نارية',
        'vehicle_model': 'Honda 2024',
        'vehicle_plate': 'ABC1234',
        'rating': 4.8,
        'total_deliveries': 150,
        'total_earnings': 5000.0,
        'wallet_balance': 250.0,
        'is_online': true,
        'latitude': 30.0722,
        'longitude': 31.2890,
        'delivery_area': 'شبرا الخيمة',
        'created_at': '2024-01-01T10:00:00.000',
      };

      final model = DriverModel.fromJson(json);

      expect(model.id, 1);
      expect(model.name, 'محمد علي');
      expect(model.phone, '01001234567');
      expect(model.email, 'mohamed@example.com');
      expect(model.photoUrl, 'https://example.com/photo.jpg');
      expect(model.vehicleType, 'دراجة نارية');
      expect(model.vehicleModel, 'Honda 2024');
      expect(model.vehiclePlate, 'ABC1234');
      expect(model.rating, 4.8);
      expect(model.totalDeliveries, 150);
      expect(model.totalEarnings, 5000.0);
      expect(model.walletBalance, 250.0);
      expect(model.isOnline, true);
      expect(model.latitude, 30.0722);
      expect(model.longitude, 31.2890);
      expect(model.deliveryArea, 'شبرا الخيمة');
      expect(model.createdAt, isNotNull);
    });

    test('fromJson handles alternative field names', () {
      final json = {
        'id': 1,
        'full_name': 'أحمد',
        'phone_number': '01009876543',
        'avatar': 'https://example.com/avatar.png',
        'rating': 4.5,
        'total_deliveries': 100,
      };

      final model = DriverModel.fromJson(json);
      expect(model.name, 'أحمد');
      expect(model.phone, '01009876543');
      expect(model.photoUrl, 'https://example.com/avatar.png');
    });

    test('fromJson handles missing fields with defaults', () {
      final json = {'id': 1, 'name': 'سائق', 'phone': '01000000000'};

      final model = DriverModel.fromJson(json);
      expect(model.rating, 0.0);
      expect(model.totalDeliveries, 0);
      expect(model.totalEarnings, 0.0);
      expect(model.walletBalance, 0.0);
      expect(model.isOnline, false);
      expect(model.email, isNull);
      expect(model.vehicleType, isNull);
      expect(model.createdAt, isNull);
    });

    test('toJson returns correct map', () {
      final model = DriverModel(
        id: 1,
        name: 'محمد علي',
        phone: '01001234567',
        rating: 4.8,
        totalDeliveries: 150,
        totalEarnings: 5000.0,
        walletBalance: 250.0,
        isOnline: true,
      );

      final json = model.toJson();

      expect(json['id'], 1);
      expect(json['name'], 'محمد علي');
      expect(json['phone'], '01001234567');
      expect(json['rating'], 4.8);
      expect(json['total_deliveries'], 150);
      expect(json['total_earnings'], 5000.0);
      expect(json['wallet_balance'], 250.0);
      expect(json['is_online'], true);
    });

    test('fromJson/toJson round trip', () {
      final original = DriverModel(
        id: 1,
        name: 'سائق اختبار',
        phone: '01001111111',
        email: 'driver@test.com',
        rating: 4.5,
        totalDeliveries: 200,
        totalEarnings: 8000.0,
        walletBalance: 500.0,
        isOnline: false,
        deliveryArea: 'شبرا',
      );

      final json = original.toJson();
      final restored = DriverModel.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.phone, original.phone);
      expect(restored.rating, original.rating);
      expect(restored.isOnline, original.isOnline);
    });

    test('copyWith creates copy with updated fields', () {
      final original = DriverModel(
        id: 1,
        name: 'محمد',
        phone: '01001234567',
      );

      final updated = original.copyWith(name: 'علي', isOnline: true);
      expect(updated.name, 'علي');
      expect(updated.isOnline, true);
      expect(updated.id, original.id);
      expect(updated.phone, original.phone);
    });

    test('fromJson parses createdAt as DateTime', () {
      final json = {
        'id': 1,
        'name': 'سائق',
        'phone': '01000000000',
        'created_at': '2024-06-15T08:30:00.000',
      };

      final model = DriverModel.fromJson(json);
      expect(model.createdAt, isNotNull);
      expect(model.createdAt!.year, 2024);
      expect(model.createdAt!.month, 6);
      expect(model.createdAt!.day, 15);
    });

    test('fromJson handles null createdAt', () {
      final json = {'id': 1, 'name': 'سائق', 'phone': '01000000000'};

      final model = DriverModel.fromJson(json);
      expect(model.createdAt, isNull);
    });
  });

  group('OrderModel (Driver)', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'order_number': 'ORD-001',
        'status': 'pending',
        'store_name': 'سوبر ماركت النور',
        'store_address': 'شبرا الخيمة',
        'customer_name': 'أحمد محمد',
        'customer_phone': '01001234567',
        'customer_address': 'المطرية، القاهرة',
        'items': [
          {
            'name': 'طماطم',
            'quantity': 2,
            'price': 15.0,
            'unit': 'كجم',
          },
        ],
        'subtotal': 30.0,
        'delivery_fee': 10.0,
        'total': 40.0,
        'distance_km': 3.5,
        'delivery_instructions': 'بجانب المسجد',
        'note': 'يرجى السرعة',
        'created_at': '2024-01-01T10:00:00.000',
      };

      final model = OrderModel.fromJson(json);

      expect(model.id, 1);
      expect(model.orderNumber, 'ORD-001');
      expect(model.status, 'pending');
      expect(model.storeName, 'سوبر ماركت النور');
      expect(model.customerName, 'أحمد محمد');
      expect(model.customerPhone, '01001234567');
      expect(model.items.length, 1);
      expect(model.subtotal, 30.0);
      expect(model.deliveryFee, 10.0);
      expect(model.total, 40.0);
      expect(model.distanceKm, 3.5);
      expect(model.createdAt, isNotNull);
    });

    test('fromJson handles empty items', () {
      final json = {
        'id': 1,
        'order_number': 'ORD-002',
        'status': 'delivered',
        'store_name': 'متجر',
        'customer_name': 'عميل',
        'customer_phone': '01000000000',
        'customer_address': 'عنوان',
        'created_at': '2024-01-01T10:00:00.000',
      };

      final model = OrderModel.fromJson(json);
      expect(model.items, isEmpty);
      expect(model.subtotal, 0.0);
      expect(model.total, 0.0);
    });

    test('fromJson handles missing fields with defaults', () {
      final json = {
        'id': 1,
        'status': 'pending',
        'store_name': 'متجر',
        'customer_name': 'عميل',
        'customer_phone': '01000000000',
        'customer_address': 'عنوان',
        'created_at': '2024-01-01T10:00:00.000',
      };

      final model = OrderModel.fromJson(json);
      expect(model.orderNumber, '#1');
      expect(model.deliveryFee, 0.0);
      expect(model.distanceKm, isNull);
    });

    test('statusLabel returns Arabic labels', () {
      final baseJson = {
        'id': 1,
        'store_name': 'متجر',
        'customer_name': 'عميل',
        'customer_phone': '01000000000',
        'customer_address': 'عنوان',
        'created_at': '2024-01-01T10:00:00.000',
      };

      final pending = OrderModel.fromJson({...baseJson, 'status': 'pending'});
      expect(pending.statusLabel, 'قيد الانتظار');

      final delivered = OrderModel.fromJson({...baseJson, 'status': 'delivered'});
      expect(delivered.statusLabel, 'تم التوصيل');

      final cancelled = OrderModel.fromJson({...baseJson, 'status': 'cancelled'});
      expect(cancelled.statusLabel, 'ملغي');
    });

    test('toJson returns correct map', () {
      final model = OrderModel(
        id: 1,
        orderNumber: 'ORD-001',
        status: 'delivered',
        storeName: 'متجر',
        customerName: 'عميل',
        customerPhone: '01000000000',
        customerAddress: 'عنوان',
        subtotal: 100.0,
        total: 100.0,
        createdAt: DateTime(2024, 1, 1),
      );

      final json = model.toJson();
      expect(json['id'], 1);
      expect(json['order_number'], 'ORD-001');
      expect(json['status'], 'delivered');
      expect(json['total'], 100.0);
    });
  });

  group('OrderItemModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'name': 'طماطم',
        'quantity': 3,
        'price': 15.0,
        'unit': 'كجم',
        'image_url': 'https://example.com/tomato.jpg',
      };

      final item = OrderItemModel.fromJson(json);

      expect(item.name, 'طماطم');
      expect(item.quantity, 3);
      expect(item.price, 15.0);
      expect(item.unit, 'كجم');
      expect(item.imageUrl, 'https://example.com/tomato.jpg');
      expect(item.totalPrice, 45.0);
    });

    test('fromJson handles alternative field name for name', () {
      final json = {
        'product_name': 'منتج بديل',
        'quantity': 1,
        'price': 25.0,
      };

      final item = OrderItemModel.fromJson(json);
      expect(item.name, 'منتج بديل');
    });

    test('fromJson handles missing field defaults', () {
      final json = {'name': 'منتج', 'price': 10.0};

      final item = OrderItemModel.fromJson(json);
      expect(item.quantity, 1);
      expect(item.unit, isNull);
      expect(item.imageUrl, isNull);
    });

    test('totalPrice computes correctly', () {
      final item = OrderItemModel(name: 'منتج', quantity: 5, price: 20.0);
      expect(item.totalPrice, 100.0);
    });

    test('toJson returns correct map', () {
      final item = OrderItemModel(
        name: 'منتج',
        quantity: 2,
        price: 15.0,
        unit: 'كجم',
      );

      final json = item.toJson();
      expect(json['name'], 'منتج');
      expect(json['quantity'], 2);
      expect(json['price'], 15.0);
    });
  });

  group('EarningModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'amount': 250.0,
        'period': 'today',
        'deliveries': 12,
        'distance_km': 45.5,
        'hours': 8.0,
        'tips': 30.0,
        'items': [
          {
            'order_id': 1,
            'order_number': 'ORD-001',
            'amount': 50.0,
            'created_at': '2024-01-01T10:00:00.000',
          },
        ],
      };

      final model = EarningModel.fromJson(json);

      expect(model.amount, 250.0);
      expect(model.period, 'today');
      expect(model.deliveries, 12);
      expect(model.distanceKm, 45.5);
      expect(model.hours, 8.0);
      expect(model.tips, 30.0);
      expect(model.items.length, 1);
      expect(model.items[0].orderId, 1);
      expect(model.items[0].amount, 50.0);
    });

    test('fromJson handles empty items', () {
      final json = {'amount': 0.0, 'period': 'today'};

      final model = EarningModel.fromJson(json);
      expect(model.items, isEmpty);
      expect(model.deliveries, 0);
      expect(model.distanceKm, 0.0);
    });
  });
}
