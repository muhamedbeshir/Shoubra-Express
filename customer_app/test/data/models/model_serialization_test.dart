import 'package:flutter_test/flutter_test.dart';
import 'package:shoubra_customer/data/models/user_model.dart';
import 'package:shoubra_customer/data/models/store_model.dart';
import 'package:shoubra_customer/data/models/product_model.dart';
import 'package:shoubra_customer/data/models/category_model.dart';
import 'package:shoubra_customer/data/models/cart_model.dart';
import 'package:shoubra_customer/data/models/order_model.dart';
import 'package:shoubra_customer/data/models/address_model.dart';
import 'package:shoubra_customer/data/models/payment_model.dart';
import 'package:shoubra_customer/data/models/coupon_model.dart';
import 'package:shoubra_customer/data/models/notification_model.dart';
import 'package:shoubra_customer/data/models/review_model.dart';

void main() {
  group('UserModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'full_name': 'أحمد محمد',
        'phone': '01001234567',
        'email': 'ahmed@example.com',
        'avatar': 'https://example.com/avatar.jpg',
        'is_active': true,
      };

      final model = UserModel.fromJson(json);

      expect(model.id, 1);
      expect(model.fullName, 'أحمد محمد');
      expect(model.phone, '01001234567');
      expect(model.email, 'ahmed@example.com');
      expect(model.avatar, 'https://example.com/avatar.jpg');
      expect(model.isActive, true);
    });

    test('fromJson handles camelCase keys', () {
      final json = {
        'id': 1,
        'fullName': 'أحمد محمد',
        'phone': '01001234567',
        'email': 'ahmed@example.com',
        'isActive': true,
      };

      final model = UserModel.fromJson(json);
      expect(model.fullName, 'أحمد محمد');
      expect(model.isActive, true);
    });

    test('fromJson handles null values', () {
      final json = {
        'id': 1,
        'full_name': 'أحمد محمد',
        'phone': '01001234567',
        'email': 'ahmed@example.com',
      };

      final model = UserModel.fromJson(json);
      expect(model.avatar, isNull);
      expect(model.isActive, true);
    });

    test('fromJson handles missing fields with defaults', () {
      final json = {
        'id': 1,
      };

      final model = UserModel.fromJson(json);
      expect(model.fullName, '');
      expect(model.phone, '');
      expect(model.email, '');
      expect(model.isActive, true);
      expect(model.avatar, isNull);
    });

    test('fromJson parses id from string', () {
      final json = {
        'id': '5',
        'full_name': 'Test',
        'phone': '01001234567',
        'email': 'test@test.com',
      };

      final model = UserModel.fromJson(json);
      expect(model.id, 5);
    });

    test('toJson returns correct map', () {
      final model = UserModel(
        id: 1,
        fullName: 'أحمد محمد',
        phone: '01001234567',
        email: 'ahmed@example.com',
        avatar: 'https://example.com/avatar.jpg',
        isActive: true,
      );

      final json = model.toJson();

      expect(json['id'], 1);
      expect(json['full_name'], 'أحمد محمد');
      expect(json['phone'], '01001234567');
      expect(json['email'], 'ahmed@example.com');
      expect(json['avatar'], 'https://example.com/avatar.jpg');
      expect(json['is_active'], true);
    });

    test('fromJson/toJson round trip', () {
      final original = UserModel(
        id: 1,
        fullName: 'أحمد محمد',
        phone: '01001234567',
        email: 'ahmed@example.com',
        avatar: 'https://example.com/avatar.jpg',
        isActive: true,
      );

      final json = original.toJson();
      final restored = UserModel.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.fullName, original.fullName);
      expect(restored.phone, original.phone);
      expect(restored.email, original.email);
      expect(restored.avatar, original.avatar);
      expect(restored.isActive, original.isActive);
    });

    test('copyWith creates copy with updated fields', () {
      final original = UserModel(
        id: 1,
        fullName: 'أحمد محمد',
        phone: '01001234567',
        email: 'ahmed@example.com',
      );

      final updated = original.copyWith(fullName: 'علي أحمد');
      expect(updated.fullName, 'علي أحمد');
      expect(updated.id, original.id);
      expect(updated.phone, original.phone);
    });

    test('equality operator works by id', () {
      final a = UserModel(id: 1, fullName: 'أحمد', phone: '0100', email: 'a@a.com');
      final b = UserModel(id: 1, fullName: 'أحمد', phone: '0100', email: 'a@a.com');
      final c = UserModel(id: 2, fullName: 'أحمد', phone: '0100', email: 'a@a.com');

      expect(a == b, true);
      expect(a == c, false);
    });
  });

  group('StoreModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'name': 'سوبر ماركت النور',
        'description': 'متجر بقالة شامل',
        'image': 'https://example.com/store.jpg',
        'logo': 'https://example.com/logo.jpg',
        'rating': 4.5,
        'delivery_fee': 15.0,
        'delivery_time': '30-45 دقيقة',
        'categories': ['خضروات', 'فواكه'],
        'is_open': true,
        'address': 'شبرا الخيمة',
        'distance': 2.5,
      };

      final model = StoreModel.fromJson(json);

      expect(model.id, 1);
      expect(model.name, 'سوبر ماركت النور');
      expect(model.description, 'متجر بقالة شامل');
      expect(model.image, 'https://example.com/store.jpg');
      expect(model.logo, 'https://example.com/logo.jpg');
      expect(model.rating, 4.5);
      expect(model.deliveryFee, 15.0);
      expect(model.deliveryTime, '30-45 دقيقة');
      expect(model.categories, ['خضروات', 'فواكه']);
      expect(model.isOpen, true);
      expect(model.address, 'شبرا الخيمة');
      expect(model.distance, 2.5);
    });

    test('fromJson handles camelCase keys', () {
      final json = {
        'id': 1,
        'name': 'متجر',
        'deliveryFee': 10.0,
        'deliveryTime': '20 دقيقة',
        'isOpen': true,
      };

      final model = StoreModel.fromJson(json);
      expect(model.deliveryFee, 10.0);
      expect(model.deliveryTime, '20 دقيقة');
      expect(model.isOpen, true);
    });

    test('fromJson handles missing fields with defaults', () {
      final json = {'id': 1, 'name': 'متجر'};

      final model = StoreModel.fromJson(json);
      expect(model.description, '');
      expect(model.rating, 0.0);
      expect(model.deliveryFee, 0.0);
      expect(model.isOpen, true);
      expect(model.categories, isEmpty);
    });

    test('toJson returns correct map', () {
      final model = StoreModel(
        id: 1,
        name: 'سوبر ماركت النور',
        rating: 4.5,
        deliveryFee: 15.0,
        deliveryTime: '30 دقيقة',
        isOpen: true,
        address: 'شبرا',
      );

      final json = model.toJson();
      expect(json['name'], 'سوبر ماركت النور');
      expect(json['rating'], 4.5);
      expect(json['delivery_fee'], 15.0);
      expect(json['is_open'], true);
    });

    test('fromJson/toJson round trip', () {
      final original = StoreModel(
        id: 1,
        name: 'متجر اختبار',
        description: 'وصف',
        rating: 4.2,
        deliveryFee: 10.0,
        deliveryTime: '20 دقيقة',
        isOpen: true,
        address: 'العنوان',
      );

      final json = original.toJson();
      final restored = StoreModel.fromJson(json);
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.rating, original.rating);
    });
  });

  group('ProductModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'name': 'طماطم',
        'description': 'طماطم طازجة',
        'images': ['https://example.com/tomato.jpg'],
        'price': 15.0,
        'old_price': 20.0,
        'unit': 'كجم',
        'in_stock': true,
        'category_id': 2,
        'store_id': 1,
        'is_favorite': false,
        'rating': 4.5,
        'ratings_count': 10,
      };

      final model = ProductModel.fromJson(json);

      expect(model.id, 1);
      expect(model.name, 'طماطم');
      expect(model.price, 15.0);
      expect(model.oldPrice, 20.0);
      expect(model.unit, 'كجم');
      expect(model.inStock, true);
      expect(model.categoryId, 2);
      expect(model.storeId, 1);
      expect(model.rating, 4.5);
      expect(model.ratingsCount, 10);
      expect(model.discountPercentage, 25);
    });

    test('fromJson handles camelCase keys', () {
      final json = {
        'id': 1,
        'name': 'منتج',
        'price': 10.0,
        'oldPrice': 15.0,
        'inStock': true,
        'categoryId': 1,
        'storeId': 1,
      };

      final model = ProductModel.fromJson(json);
      expect(model.oldPrice, 15.0);
      expect(model.inStock, true);
    });

    test('discountPercentage returns null when no oldPrice', () {
      final product = ProductModel(
        id: 1,
        name: 'منتج',
        price: 10.0,
        categoryId: 1,
        storeId: 1,
      );

      expect(product.discountPercentage, isNull);
    });

    test('discountPercentage calculates correctly', () {
      final product = ProductModel(
        id: 1,
        name: 'منتج',
        price: 15.0,
        oldPrice: 20.0,
        categoryId: 1,
        storeId: 1,
      );

      expect(product.discountPercentage, 25);
    });

    test('toJson returns correct map', () {
      final model = ProductModel(
        id: 1,
        name: 'منتج',
        price: 15.0,
        categoryId: 1,
        storeId: 1,
      );

      final json = model.toJson();
      expect(json['name'], 'منتج');
      expect(json['price'], 15.0);
      expect(json['is_favorite'], false);
    });
  });

  group('CategoryModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'name': 'خضروات',
        'icon': '🥦',
        'image': 'https://example.com/veg.jpg',
        'parent_id': null,
        'subcategories': [
          {'id': 2, 'name': 'طماطم'},
        ],
      };

      final model = CategoryModel.fromJson(json);

      expect(model.id, 1);
      expect(model.name, 'خضروات');
      expect(model.icon, '🥦');
      expect(model.parentId, isNull);
      expect(model.isParent, true);
      expect(model.subcategories.length, 1);
      expect(model.subcategories[0].name, 'طماطم');
    });

    test('fromJson handles subcategories recursion', () {
      final json = {
        'id': 1,
        'name': 'ألبان',
        'subcategories': [
          {
            'id': 2,
            'name': 'جبن',
            'subcategories': [
              {'id': 3, 'name': 'جبن أبيض'},
            ],
          },
        ],
      };

      final model = CategoryModel.fromJson(json);
      expect(model.subcategories[0].subcategories[0].name, 'جبن أبيض');
    });

    test('toJson returns correct map with subcategories', () {
      final sub = CategoryModel(id: 2, name: 'جبن');
      final model = CategoryModel(id: 1, name: 'ألبان', subcategories: [sub]);

      final json = model.toJson();
      expect(json['subcategories'], isA<List>());
      expect((json['subcategories'] as List).length, 1);
    });
  });

  group('CartItem', () {
    test('fromJson creates item with embedded product', () {
      final json = {
        'id': 1,
        'product': {
          'id': 1,
          'name': 'طماطم',
          'price': 15.0,
          'category_id': 1,
          'store_id': 1,
        },
        'quantity': 2,
        'unit_price': 15.0,
        'total_price': 30.0,
      };

      final item = CartItem.fromJson(json);

      expect(item.id, 1);
      expect(item.product.name, 'طماطم');
      expect(item.quantity, 2);
      expect(item.unitPrice, 15.0);
      expect(item.totalPrice, 30.0);
    });

    test('fromJson creates item with flat product fields', () {
      final json = {
        'id': 1,
        'product_id': 1,
        'product_name': 'منتج',
        'quantity': 1,
        'unit_price': 10.0,
        'total_price': 10.0,
        'category_id': 1,
        'store_id': 1,
      };

      final item = CartItem.fromJson(json);
      expect(item.product.name, 'منتج');
      expect(item.product.id, 1);
    });

    test('toJson returns correct map', () {
      final product = ProductModel(id: 1, name: 'منتج', price: 10.0, categoryId: 1, storeId: 1);
      final item = CartItem(id: 1, product: product, quantity: 2, unitPrice: 10.0, totalPrice: 20.0);

      final json = item.toJson();
      expect(json['quantity'], 2);
      expect(json['unit_price'], 10.0);
      expect(json['total_price'], 20.0);
      expect(json['product'], isA<Map<String, dynamic>>());
    });
  });

  group('Cart', () {
    test('fromJson creates cart with items', () {
      final json = {
        'id': 'cart_1',
        'items': [
          {
            'id': 1,
            'product': {'id': 1, 'name': 'منتج', 'price': 10.0, 'category_id': 1, 'store_id': 1},
            'quantity': 2,
            'unit_price': 10.0,
            'total_price': 20.0,
          },
        ],
        'store_id': 1,
        'subtotal': 20.0,
        'delivery_fee': 10.0,
        'discount': 5.0,
        'total': 25.0,
      };

      final cart = Cart.fromJson(json);

      expect(cart.id, 'cart_1');
      expect(cart.items.length, 1);
      expect(cart.subtotal, 20.0);
      expect(cart.deliveryFee, 10.0);
      expect(cart.discount, 5.0);
      expect(cart.total, 25.0);
      expect(cart.itemCount, 2);
    });

    test('itemCount sums quantities', () {
      final product = ProductModel(id: 1, name: 'منتج', price: 10.0, categoryId: 1, storeId: 1);
      final cart = Cart(
        id: 'cart_1',
        items: [
          CartItem(id: 1, product: product, quantity: 2, unitPrice: 10.0, totalPrice: 20.0),
          CartItem(id: 2, product: product, quantity: 3, unitPrice: 10.0, totalPrice: 30.0),
        ],
        total: 50.0,
      );

      expect(cart.itemCount, 5);
    });

    test('toJson returns correct map', () {
      final product = ProductModel(id: 1, name: 'منتج', price: 10.0, categoryId: 1, storeId: 1);
      final cart = Cart(
        id: 'cart_1',
        items: [CartItem(id: 1, product: product, quantity: 1, unitPrice: 10.0, totalPrice: 10.0)],
        subtotal: 10.0,
        total: 10.0,
        storeId: 1,
      );

      final json = cart.toJson();
      expect(json['id'], 'cart_1');
      expect(json['store_id'], 1);
      expect(json['items'], isA<List>());
    });
  });

  group('OrderModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'order_number': 'ORD-001',
        'items': [],
        'subtotal': 100.0,
        'delivery_fee': 15.0,
        'discount': 10.0,
        'total': 105.0,
        'status': 'pending',
        'payment_method': 'cod',
        'created_at': '2024-01-01T10:00:00.000',
        'store_id': 1,
        'store_name': 'متجر',
      };

      final model = OrderModel.fromJson(json);

      expect(model.id, 1);
      expect(model.orderNumber, 'ORD-001');
      expect(model.subtotal, 100.0);
      expect(model.total, 105.0);
      expect(model.status, OrderStatus.pending);
      expect(model.storeName, 'متجر');
    });

    test('fromJson handles delivery address', () {
      final json = {
        'id': 1,
        'order_number': 'ORD-001',
        'items': [],
        'status': 'delivered',
        'created_at': '2024-01-01T10:00:00.000',
        'delivery_address': {
          'id': 1,
          'label': 'المنزل',
          'full_address': 'شبرا',
          'latitude': 30.0,
          'longitude': 31.0,
        },
        'delivered_at': '2024-01-01T12:00:00.000',
      };

      final model = OrderModel.fromJson(json);
      expect(model.status, OrderStatus.delivered);
      expect(model.deliveryAddress, isNotNull);
      expect(model.deliveryAddress!.label, 'المنزل');
      expect(model.deliveredAt, isNotNull);
    });

    test('OrderStatus.fromString handles various formats', () {
      expect(OrderStatus.fromString('pending'), OrderStatus.pending);
      expect(OrderStatus.fromString('out_for_delivery'), OrderStatus.outForDelivery);
      expect(OrderStatus.fromString('delivered'), OrderStatus.delivered);
      expect(OrderStatus.fromString('cancelled'), OrderStatus.cancelled);
      expect(OrderStatus.fromString('unknown_status'), OrderStatus.pending);
    });

    test('OrderStatus.isActive and isFinished', () {
      expect(OrderStatus.pending.isActive, false);
      expect(OrderStatus.confirmed.isActive, true);
      expect(OrderStatus.preparing.isActive, true);
      expect(OrderStatus.outForDelivery.isActive, true);
      expect(OrderStatus.delivered.isFinished, true);
      expect(OrderStatus.cancelled.isFinished, true);
      expect(OrderStatus.refunded.isFinished, true);
    });

    test('toJson returns correct map', () {
      final model = OrderModel(
        id: 1,
        orderNumber: 'ORD-001',
        subtotal: 100.0,
        total: 100.0,
        status: OrderStatus.delivered,
        createdAt: DateTime(2024, 1, 1),
      );

      final json = model.toJson();
      expect(json['order_number'], 'ORD-001');
      expect(json['status'], 'delivered');
    });
  });

  group('AddressModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'label': 'المنزل',
        'full_address': 'شبرا الخيمة، المطرية',
        'latitude': 30.0722,
        'longitude': 31.2890,
        'building': 'مبنى 5',
        'floor': '3',
        'apartment': '12',
        'landmark': 'بجانب المسجد',
        'phone': '01001234567',
        'is_default': true,
      };

      final model = AddressModel.fromJson(json);

      expect(model.id, 1);
      expect(model.label, 'المنزل');
      expect(model.fullAddress, 'شبرا الخيمة، المطرية');
      expect(model.latitude, 30.0722);
      expect(model.longitude, 31.2890);
      expect(model.building, 'مبنى 5');
      expect(model.floor, '3');
      expect(model.apartment, '12');
      expect(model.isDefault, true);
    });

    test('fromJson handles camelCase keys', () {
      final json = {
        'id': 1,
        'label': 'العمل',
        'fullAddress': 'عنوان العمل',
        'latitude': 30.0,
        'longitude': 31.0,
        'isDefault': true,
      };

      final model = AddressModel.fromJson(json);
      expect(model.fullAddress, 'عنوان العمل');
      expect(model.isDefault, true);
    });

    test('toJson returns correct map', () {
      final model = AddressModel(
        id: 1,
        label: 'المنزل',
        fullAddress: 'شبرا',
        latitude: 30.0,
        longitude: 31.0,
        isDefault: true,
      );

      final json = model.toJson();
      expect(json['label'], 'المنزل');
      expect(json['is_default'], true);
      expect(json['latitude'], 30.0);
    });
  });

  group('PaymentMethod', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'name': 'الدفع عند الاستلام',
        'type': 'cod',
        'description': 'الدفع نقداً عند التوصيل',
        'icon': 'https://example.com/cod.png',
      };

      final method = PaymentMethod.fromJson(json);

      expect(method.id, 1);
      expect(method.name, 'الدفع عند الاستلام');
      expect(method.type, 'cod');
      expect(method.icon, 'https://example.com/cod.png');
    });

    test('fromJson handles missing fields', () {
      final json = {'id': 1, 'name': 'بطاقة', 'type': 'card'};

      final method = PaymentMethod.fromJson(json);
      expect(method.description, '');
      expect(method.icon, isNull);
    });

    test('toJson returns correct map', () {
      final method = PaymentMethod(id: 1, name: 'محفظة', type: 'wallet');
      final json = method.toJson();
      expect(json['name'], 'محفظة');
      expect(json['type'], 'wallet');
    });
  });

  group('Wallet', () {
    test('fromJson creates wallet correctly', () {
      final json = {'balance': 250.50, 'currency': 'EGP'};

      final wallet = Wallet.fromJson(json);
      expect(wallet.balance, 250.50);
      expect(wallet.currency, 'EGP');
    });

    test('fromJson uses defaults for missing fields', () {
      final wallet = Wallet.fromJson({});
      expect(wallet.balance, 0.0);
      expect(wallet.currency, 'EGP');
    });

    test('toJson returns correct map', () {
      final wallet = Wallet(balance: 100.0, currency: 'EGP');
      final json = wallet.toJson();
      expect(json['balance'], 100.0);
      expect(json['currency'], 'EGP');
    });
  });

  group('Transaction', () {
    test('fromJson creates transaction correctly', () {
      final json = {
        'id': 1,
        'type': 'deposit',
        'amount': 500.0,
        'description': 'إيداع في المحفظة',
        'date': '2024-01-01T10:00:00.000',
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.id, 1);
      expect(transaction.type, TransactionType.deposit);
      expect(transaction.amount, 500.0);
      expect(transaction.isCredit, true);
      expect(transaction.isDebit, false);
    });

    test('fromJson handles payment type', () {
      final json = {
        'id': 2,
        'type': 'payment',
        'amount': 100.0,
        'description': 'دفع طلبية',
        'date': '2024-01-01T10:00:00.000',
      };

      final transaction = Transaction.fromJson(json);
      expect(transaction.type, TransactionType.payment);
      expect(transaction.isCredit, false);
      expect(transaction.isDebit, true);
    });

    test('toJson returns correct map', () {
      final transaction = Transaction(
        id: 1,
        type: TransactionType.deposit,
        amount: 500.0,
        description: 'إيداع',
        date: DateTime(2024, 1, 1),
      );

      final json = transaction.toJson();
      expect(json['type'], 'deposit');
      expect(json['amount'], 500.0);
    });
  });

  group('CouponModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'code': 'SAVE20',
        'description': 'خصم 20%',
        'discount_value': 20.0,
        'discount_type': 'percentage',
        'min_order_amount': 100.0,
        'max_discount': 50.0,
        'valid_until': '2025-12-31T23:59:59.000',
        'is_valid': true,
        'is_used': false,
      };

      final coupon = CouponModel.fromJson(json);

      expect(coupon.id, 1);
      expect(coupon.code, 'SAVE20');
      expect(coupon.discountValue, 20.0);
      expect(coupon.discountType, 'percentage');
      expect(coupon.minOrderAmount, 100.0);
      expect(coupon.maxDiscount, 50.0);
      expect(coupon.isValid, true);
    });

    test('calculateDiscount for percentage type', () {
      final coupon = CouponModel(
        id: 1,
        code: 'SAVE20',
        discountValue: 20.0,
        discountType: 'percentage',
        maxDiscount: 50.0,
        isValid: true,
      );

      expect(coupon.calculateDiscount(200.0), 40.0);
      expect(coupon.calculateDiscount(300.0), 50.0); // capped at maxDiscount
    });

    test('calculateDiscount for fixed type', () {
      final coupon = CouponModel(
        id: 1,
        code: 'FLAT10',
        discountValue: 10.0,
        discountType: 'fixed',
        isValid: true,
      );

      expect(coupon.calculateDiscount(100.0), 10.0);
    });

    test('calculateDiscount returns 0 for invalid coupon', () {
      final coupon = CouponModel(
        id: 1,
        code: 'USED',
        discountValue: 20.0,
        discountType: 'fixed',
        isValid: false,
      );

      expect(coupon.calculateDiscount(100.0), 0.0);
    });

    test('calculateDiscount returns 0 when min order not met', () {
      final coupon = CouponModel(
        id: 1,
        code: 'MIN100',
        discountValue: 10.0,
        discountType: 'fixed',
        minOrderAmount: 100.0,
        isValid: true,
      );

      expect(coupon.calculateDiscount(50.0), 0.0);
      expect(coupon.calculateDiscount(100.0), 10.0);
    });

    test('toJson returns correct map', () {
      final coupon = CouponModel(
        id: 1,
        code: 'SAVE20',
        discountValue: 20.0,
        discountType: 'percentage',
        isValid: true,
      );

      final json = coupon.toJson();
      expect(json['code'], 'SAVE20');
      expect(json['discount_value'], 20.0);
      expect(json['is_valid'], true);
    });
  });

  group('NotificationModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'title': 'طلب جديد',
        'body': 'تم تأكيد طلبك #ORD-001',
        'image': 'https://example.com/notif.png',
        'type': 'order',
        'reference_id': 1,
        'is_read': false,
        'created_at': '2024-01-01T10:00:00.000',
      };

      final model = NotificationModel.fromJson(json);

      expect(model.id, 1);
      expect(model.title, 'طلب جديد');
      expect(model.body, 'تم تأكيد طلبك #ORD-001');
      expect(model.type, 'order');
      expect(model.referenceId, 1);
      expect(model.isRead, false);
    });

    test('fromJson handles camelCase keys', () {
      final json = {
        'id': 1,
        'title': 'عنوان',
        'body': 'نص',
        'referenceId': 5,
        'isRead': true,
        'createdAt': '2024-01-01T10:00:00.000',
      };

      final model = NotificationModel.fromJson(json);
      expect(model.referenceId, 5);
      expect(model.isRead, true);
    });

    test('toJson returns correct map', () {
      final model = NotificationModel(
        id: 1,
        title: 'إشعار',
        body: 'محتوى الإشعار',
        createdAt: DateTime(2024, 1, 1),
      );

      final json = model.toJson();
      expect(json['title'], 'إشعار');
      expect(json['body'], 'محتوى الإشعار');
      expect(json['is_read'], false);
    });
  });

  group('ReviewModel', () {
    test('fromJson creates model correctly', () {
      final json = {
        'id': 1,
        'product_id': 10,
        'user_id': 5,
        'user_name': 'أحمد',
        'user_avatar': 'https://example.com/avatar.jpg',
        'rating': 4.5,
        'comment': 'منتج ممتاز',
        'created_at': '2024-01-01T10:00:00.000',
        'images': ['https://example.com/img1.jpg'],
      };

      final review = ReviewModel.fromJson(json);

      expect(review.id, 1);
      expect(review.productId, 10);
      expect(review.userId, 5);
      expect(review.userName, 'أحمد');
      expect(review.rating, 4.5);
      expect(review.comment, 'منتج ممتاز');
      expect(review.images.length, 1);
    });

    test('fromJson handles camelCase keys', () {
      final json = {
        'id': 1,
        'productId': 10,
        'userId': 5,
        'userName': 'محمد',
        'rating': 5.0,
        'createdAt': '2024-01-01T10:00:00.000',
      };

      final review = ReviewModel.fromJson(json);
      expect(review.productId, 10);
      expect(review.userName, 'محمد');
    });

    test('fromJson handles alternative field names', () {
      final json = {
        'id': 1,
        'product_id': 10,
        'user_id': 5,
        'name': 'علي',
        'avatar': 'https://example.com/avatar.jpg',
        'rating': 3.0,
        'created_at': '2024-01-01T10:00:00.000',
      };

      final review = ReviewModel.fromJson(json);
      expect(review.userName, 'علي');
      expect(review.userAvatar, 'https://example.com/avatar.jpg');
    });

    test('toJson returns correct map', () {
      final review = ReviewModel(
        id: 1,
        productId: 10,
        userId: 5,
        userName: 'أحمد',
        rating: 4.0,
        comment: 'جيد',
        createdAt: DateTime(2024, 1, 1),
      );

      final json = review.toJson();
      expect(json['product_id'], 10);
      expect(json['user_id'], 5);
      expect(json['rating'], 4.0);
      expect(json['comment'], 'جيد');
    });
  });
}
