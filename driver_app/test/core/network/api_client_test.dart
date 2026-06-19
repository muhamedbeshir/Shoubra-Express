import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:driver_app/core/network/api_exceptions.dart';
import 'package:driver_app/core/network/api_interceptors.dart';
import 'package:driver_app/core/constants/app_constants.dart';
import '../../helpers/fake_flutter_secure_storage.dart';

void main() {
  late FakeFlutterSecureStorage fakeStorage;

  setUp(() {
    fakeStorage = FakeFlutterSecureStorage();
  });

  group('Dio configuration', () {
    test('AuthInterceptor adds Authorization header when token exists', () async {
      await fakeStorage.write(key: AppConstants.tokenKey, value: 'test_token');

      final interceptor = AuthInterceptor(fakeStorage);
      final options = RequestOptions(path: '/test');
      final handler = RequestInterceptorHandler();

      interceptor.onRequest(options, handler);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(options.headers['Authorization'], 'Bearer test_token');
      expect(options.headers['Accept'], 'application/json');
      expect(options.headers['Content-Type'], 'application/json');
    });

    test('AuthInterceptor skips Authorization header when no token', () async {
      final interceptor = AuthInterceptor(fakeStorage);
      final options = RequestOptions(path: '/test');
      final handler = RequestInterceptorHandler();

      interceptor.onRequest(options, handler);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(options.headers.containsKey('Authorization'), false);
    });
  });

  group('LoggingInterceptor', () {
    test('does not interfere with request flow', () {
      final interceptor = LoggingInterceptor();
      final options = RequestOptions(path: '/test');
      final handler = RequestInterceptorHandler();

      interceptor.onRequest(options, handler);
    });
  });
}
