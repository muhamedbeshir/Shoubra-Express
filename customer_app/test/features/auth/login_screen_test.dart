import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:shoubra_customer/core/constants/api_constants.dart';
import 'package:shoubra_customer/core/network/api_client.dart';
import 'package:shoubra_customer/data/repositories/auth_repository.dart';
import 'package:shoubra_customer/features/auth/login_screen.dart';
import 'package:shoubra_customer/providers/auth_provider.dart';

/// Mock HTTP client adapter.
class MockLoginAdapter implements HttpClientAdapter {
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    requestCount++;
    return ResponseBody.fromString(
      jsonEncode({
        'token': 'test_token',
        'user': {
          'id': 1,
          'full_name': 'أحمد محمد',
          'phone': '01001234567',
          'email': 'ahmed@example.com',
        },
      }),
      200,
      headers: {'content-type': ['application/json']},
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget createLoginTestWidget() {
  ApiClient.init();
  final client = ApiClient();
  client.dio.httpClientAdapter = MockLoginAdapter();

  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(AuthRepository(client)),
    ],
    child: const MaterialApp(
      home: LoginScreen(),
    ),
  );
}

void main() {
  tearDown(() {
    ApiClient().dispose();
  });

  group('LoginScreen', () {
    testWidgets('renders login form with all fields', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      // Check for app branding
      expect(find.text('شبرا إكسبرس'), findsOneWidget);
      expect(find.text('سجل دخولك لمتابعة التسوق'), findsOneWidget);

      // Check for login button
      expect(find.text('تسجيل الدخول'), findsOneWidget);

      // Check for forgot password link
      expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);

      // Check for register link (note: there's a trailing space in the source)
      expect(find.textContaining('ليس لديك حساب؟'), findsOneWidget);
      expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    });

    testWidgets('shows validation errors for empty fields on submit', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      // Find the login button and tap it
      final loginButton = find.text('تسجيل الدخول');
      expect(loginButton, findsOneWidget);

      // Tap login button without filling fields
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // Validation errors should appear
      expect(find.text('يرجى إدخال رقم الهاتف'), findsOneWidget);
      expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
    });

    testWidgets('shows validation error for short phone number', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      // Enter invalid phone and valid password
      await tester.enterText(find.byType(TextFormField).first, '010');
      await tester.enterText(find.byType(TextFormField).last, 'pass1234');

      // Tap login button
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();

      // Should show phone validation error
      expect(find.text('رقم الهاتف يجب أن يكون 11 رقمًا'), findsOneWidget);
    });

    testWidgets('shows validation error for short password', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      // Enter valid phone but short password
      final phoneFields = find.byType(TextFormField);
      await tester.enterText(phoneFields.first, '01001234567');
      await tester.enterText(phoneFields.last, 'short');

      // Tap login button
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();

      // Should show password validation error
      expect(find.text('كلمة المرور يجب أن تكون 8 أحرف على الأقل'), findsOneWidget);
    });

    testWidgets('renders the SE logo', (WidgetTester tester) async {
      await tester.pumpWidget(createLoginTestWidget());
      await tester.pump();

      expect(find.text('SE'), findsOneWidget);
    });
  });
}
