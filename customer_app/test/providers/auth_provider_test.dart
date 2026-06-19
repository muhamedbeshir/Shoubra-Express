import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:shoubra_customer/core/constants/api_constants.dart';
import 'package:shoubra_customer/core/network/api_client.dart';
import 'package:shoubra_customer/data/repositories/auth_repository.dart';
import 'package:shoubra_customer/providers/auth_provider.dart';

/// A flexible mock HTTP client adapter that maps request paths to responses.
class MockHttpClientAdapter implements HttpClientAdapter {
  final Map<String, Map<String, dynamic>> _responses = {};
  final Map<String, int> _statusCodes = {};

  void addResponse(String path, Map<String, dynamic> data, {int statusCode = 200}) {
    _responses[path] = data;
    _statusCodes[path] = statusCode;
  }

  void addLoginResponse({bool fail = false}) {
    if (fail) {
      addResponse(ApiConstants.login, {}, statusCode: 401);
    } else {
      addResponse(ApiConstants.login, {
        'token': 'test_token',
        'user': {
          'id': 1,
          'full_name': 'أحمد محمد',
          'phone': '01001234567',
          'email': 'ahmed@example.com',
          'is_active': true,
        },
      });
    }
  }

  void addRegisterResponse() {
    addResponse(ApiConstants.register, {
      'token': 'reg_token',
      'user': {
        'id': 2,
        'full_name': 'مستخدم جديد',
        'phone': '01005555555',
        'email': 'new@test.com',
        'is_active': true,
      },
    });
  }

  void addProfileResponse() {
    addResponse(ApiConstants.profile, {
      'user': {
        'id': 1,
        'full_name': 'اسم محدث',
        'phone': '01009999999',
        'email': 'updated@test.com',
        'is_active': true,
      },
    });
  }

  void addLogoutResponse() {
    addResponse(ApiConstants.logout, {});
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    for (final entry in _responses.entries) {
      if (options.path.contains(entry.key)) {
        final statusCode = _statusCodes[entry.key] ?? 200;
        return ResponseBody.fromString(
          jsonEncode(entry.value),
          statusCode,
          headers: {'content-type': ['application/json']},
        );
      }
    }
    return ResponseBody.fromString(
      jsonEncode({'detail': 'Not found'}),
      404,
      headers: {'content-type': ['application/json']},
    );
  }

  @override
  void close({bool force = false}) {}
}

ProviderContainer createContainer(MockHttpClientAdapter adapter) {
  ApiClient.init();
  final client = ApiClient();
  client.dio.httpClientAdapter = adapter;

  return ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(AuthRepository(client)),
    ],
  );
}

void main() {
  group('AuthState', () {
    test('initial state is unauthenticated', () {
      final adapter = MockHttpClientAdapter();
      final container = createContainer(adapter);
      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.isLoading, false);
      expect(state.user, isNull);
      expect(state.error, isNull);
      container.dispose();
      ApiClient().dispose();
    });

    test('AuthState.initial() creates correct state', () {
      const state = AuthState.initial();
      expect(state.isAuthenticated, false);
      expect(state.isLoading, false);
      expect(state.user, isNull);
    });
  });

  group('AuthNotifier', () {
    test('login sets authenticated state on success', () async {
      final adapter = MockHttpClientAdapter();
      adapter.addLoginResponse();
      final container = createContainer(adapter);

      final notifier = container.read(authProvider.notifier);
      await notifier.login(phone: '01001234567', password: 'password123');

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.isLoading, false);
      expect(state.user, isNotNull);
      expect(state.user!.fullName, 'أحمد محمد');
      expect(state.error, isNull);

      container.dispose();
      ApiClient().dispose();
    });

    test('logout clears state', () async {
      final adapter = MockHttpClientAdapter();
      adapter.addLoginResponse();
      adapter.addLogoutResponse();
      final container = createContainer(adapter);

      final notifier = container.read(authProvider.notifier);
      await notifier.login(phone: '01001234567', password: 'pass');
      expect(container.read(authProvider).isAuthenticated, true);

      await notifier.logout();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.isLoggingOut, false);

      container.dispose();
      ApiClient().dispose();
    });

    test('register sets authenticated state on success', () async {
      final adapter = MockHttpClientAdapter();
      adapter.addRegisterResponse();
      final container = createContainer(adapter);

      final notifier = container.read(authProvider.notifier);
      await notifier.register(
        fullName: 'مستخدم جديد',
        phone: '01005555555',
        email: 'new@test.com',
        password: 'pass123',
      );

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.user, isNotNull);
      expect(state.user!.fullName, 'مستخدم جديد');

      container.dispose();
      ApiClient().dispose();
    });

    test('getProfile updates user', () async {
      final adapter = MockHttpClientAdapter();
      adapter.addLoginResponse();
      adapter.addProfileResponse();
      final container = createContainer(adapter);

      final notifier = container.read(authProvider.notifier);
      await notifier.login(phone: '01001234567', password: 'pass');
      await notifier.getProfile();

      final state = container.read(authProvider);
      expect(state.user!.fullName, 'اسم محدث');
      expect(state.user!.phone, '01009999999');

      container.dispose();
      ApiClient().dispose();
    });

    test('clearError removes error message', () async {
      final adapter = MockHttpClientAdapter();
      adapter.addLoginResponse(fail: true);
      final container = createContainer(adapter);

      final notifier = container.read(authProvider.notifier);
      await notifier.login(phone: '01001234567', password: 'wrong');
      expect(container.read(authProvider).error, isNotNull);

      notifier.clearError();
      expect(container.read(authProvider).error, isNull);

      container.dispose();
      ApiClient().dispose();
    });

    test('handles API errors gracefully', () async {
      final adapter = MockHttpClientAdapter();
      adapter.addLoginResponse(fail: true);
      final container = createContainer(adapter);

      final notifier = container.read(authProvider.notifier);
      await notifier.login(phone: '01001234567', password: 'wrong');

      final state = container.read(authProvider);
      expect(state.error, isNotNull);
      expect(state.error, isA<String>());
      expect(state.error!.isNotEmpty, true);

      container.dispose();
      ApiClient().dispose();
    });
  });
}
