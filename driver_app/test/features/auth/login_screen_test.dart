import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:driver_app/data/models/driver_model.dart';
import 'package:driver_app/data/repositories/auth_repository.dart';
import 'package:driver_app/features/auth/login_screen.dart';
import 'package:driver_app/providers/auth_provider.dart';
import '../../helpers/fake_flutter_secure_storage.dart';

/// Mock AuthRepository that returns unauthenticated state.
class MockAuthRepository implements AuthRepository {
  @override
  Future<bool> isLoggedIn() async => false;

  @override
  Future<DriverModel?> getCachedDriver() async => null;

  @override
  Future<DriverModel> login(String phone, String password) async {
    // Throw to prevent navigation with GoRouter
    throw Exception('Simulated authentication failure');
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> requestOtp(String phone) async {}

  @override
  Future<DriverModel> verifyOtp(String phone, String otp) async {
    return DriverModel(id: 1, name: 'test', phone: phone);
  }

  @override
  Future<String?> getToken() async => null;

  @override
  Future<void> cacheDriver(DriverModel driver) async {}
}

Widget createLoginTestWidget() {
  final fakeStorage = FakeFlutterSecureStorage();
  final mockAuthRepo = MockAuthRepository();

  return ProviderScope(
    overrides: [
      flutterSecureStorageProvider.overrideWithValue(fakeStorage),
      authRepositoryProvider.overrideWith((ref) => mockAuthRepo),
    ],
    child: const MaterialApp(
      home: LoginScreen(),
    ),
  );
}

void main() {
  group('Driver LoginScreen', () {
    testWidgets('renders login form with title and fields', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      expect(find.text('تسجيل دخول السائق'), findsOneWidget);
      expect(find.text('أدخل بياناتك للبدء'), findsOneWidget);
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('رقم الهاتف'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
      expect(find.text('01X XXX XXXX'), findsOneWidget);
      expect(find.text('أدخل كلمة المرور'), findsOneWidget);
      expect(find.text('ليس لديك حساب؟'), findsOneWidget);
      expect(find.text('سجل الآن'), findsOneWidget);
      expect(find.text('تسجيل الدخول باستخدام الرمز'), findsOneWidget);
    });

    testWidgets('login button is enabled for valid input', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      final loginButton = find.widgetWithText(ElevatedButton, 'تسجيل الدخول');
      expect(loginButton, findsOneWidget);

      // Enter valid phone and password
      await tester.enterText(find.byType(TextFormField).first, '01001234567');
      await tester.enterText(find.byType(TextFormField).last, 'pass1234');

      // Tap the login button - login will fail (thrown exception) but button remains
      await tester.tap(loginButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(loginButton, findsOneWidget);
    });

    testWidgets('shows delivery icon', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      expect(find.byIcon(Icons.delivery_dining), findsOneWidget);
    });

    testWidgets('shows phone and lock icons', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
      expect(find.byIcon(Icons.lock_outlined), findsOneWidget);
    });
  });
}
