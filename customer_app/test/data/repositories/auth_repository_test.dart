import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:shoubra_customer/core/constants/api_constants.dart';
import 'package:shoubra_customer/core/network/api_client.dart';
import 'package:shoubra_customer/core/network/api_exception.dart';
import 'package:shoubra_customer/data/models/user_model.dart';
import 'package:shoubra_customer/data/repositories/auth_repository.dart';

/// A mock HTTP client adapter that returns canned responses based on path.
class MockHttpClientAdapter implements HttpClientAdapter {
  final Map<String, Map<String, dynamic>> _responses = {};
  final List<String> _requestedPaths = [];

  void addResponse(String path, Map<String, dynamic> data, {int statusCode = 200}) {
    _responses[path] = {'data': data, 'statusCode': statusCode};
  }

  void addEmptyResponse(String path) {
    _responses[path] = {'data': <String, dynamic>{}, 'statusCode': 200};
  }

  bool get wasPathCalled => _requestedPaths.isNotEmpty;

  bool calledPath(String path) => _requestedPaths.any((p) => p.contains(path));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    _requestedPaths.add(options.path);
    final mockResponse = _responses[options.path];
    if (mockResponse != null) {
      final responseData = mockResponse['data'] as Map<String, dynamic>;
      final statusCode = mockResponse['statusCode'] as int;
      return ResponseBody.fromString(
        jsonEncode(responseData),
        statusCode,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'detail': 'Not found'}),
      404,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A wrapper to set up ApiClient with a mock adapter.
class MockApiClientHelper {
  late final MockHttpClientAdapter _adapter;
  late final ApiClient _client;

  MockApiClientHelper() {
    _adapter = MockHttpClientAdapter();
    ApiClient.init();
    _client = ApiClient();
    _client.dio.httpClientAdapter = _adapter;
  }

  MockHttpClientAdapter get adapter => _adapter;
  ApiClient get client => _client;

  void addLoginResponse({Map<String, dynamic>? userJson, String? token}) {
    adapter.addResponse(ApiConstants.login, {
      'token': token ?? 'mock_token_123',
      'user': userJson ??
          {
            'id': 1,
            'full_name': 'أحمد محمد',
            'phone': '01001234567',
            'email': 'ahmed@example.com',
            'is_active': true,
          },
    });
  }

  void addRegisterResponse({Map<String, dynamic>? userJson, String? token}) {
    adapter.addResponse(ApiConstants.register, {
      'token': token ?? 'mock_token_456',
      'user': userJson ??
          {
            'id': 2,
            'full_name': 'علي أحمد',
            'phone': '01009876543',
            'email': 'ali@example.com',
            'is_active': true,
          },
    });
  }

  void addProfileResponse({Map<String, dynamic>? userJson}) {
    adapter.addResponse(ApiConstants.profile, {
      'user': userJson ??
          {
            'id': 1,
            'full_name': 'أحمد محمد',
            'phone': '01001234567',
            'email': 'ahmed@example.com',
            'is_active': true,
          },
    });
  }

  void addLogoutResponse() {
    adapter.addEmptyResponse(ApiConstants.logout);
  }

  void dispose() {
    _client.dispose();
  }
}

void main() {
  group('AuthRepository', () {
    late MockApiClientHelper mockHelper;
    late AuthRepository repository;

    setUp(() {
      mockHelper = MockApiClientHelper();
      repository = AuthRepository(mockHelper.client);
    });

    tearDown(() {
      mockHelper.dispose();
    });

    group('login', () {
      test('returns UserModel on successful login', () async {
        mockHelper.addLoginResponse();

        final user = await repository.login(
          phone: '01001234567',
          password: 'password123',
        );

        expect(user, isA<UserModel>());
        expect(user.id, 1);
        expect(user.fullName, 'أحمد محمد');
        expect(user.phone, '01001234567');
        expect(mockHelper.adapter.calledPath(ApiConstants.login), true);
      });

      test('stores token from response', () async {
        mockHelper.addLoginResponse(token: 'test_auth_token');

        await repository.login(
          phone: '01001234567',
          password: 'password123',
        );

        // Token should be set in Dio headers
        expect(mockHelper.client.dio.options.headers['Authorization'], 'Bearer test_auth_token');
      });

      test('handles response with access token field', () async {
        mockHelper.adapter.addResponse(ApiConstants.login, {
          'access': 'access_token_123',
          'user': {
            'id': 1,
            'full_name': 'أحمد',
            'phone': '01001234567',
            'email': 'a@a.com',
          },
        });

        await repository.login(phone: '01001234567', password: 'pass');
        expect(mockHelper.client.dio.options.headers['Authorization'], 'Bearer access_token_123');
      });

      test('handles response with user data at root', () async {
        mockHelper.adapter.addResponse(ApiConstants.login, {
          'id': 3,
          'full_name': 'مستخدم مباشر',
          'phone': '01001111111',
          'email': 'direct@test.com',
        });

        final user = await repository.login(phone: '01001111111', password: 'pass');
        expect(user.id, 3);
        expect(user.fullName, 'مستخدم مباشر');
      });

      test('throws ApiException on network error', () async {
        // Make the adapter throw for login
        mockHelper.adapter.addResponse(ApiConstants.login, {}, statusCode: 500);

        try {
          await repository.login(phone: '01001234567', password: 'pass');
          fail('Expected ApiException was not thrown');
        } on ApiException {
          // Expected
        }
      });
    });

    group('register', () {
      test('returns UserModel on successful registration', () async {
        mockHelper.addRegisterResponse();

        final user = await repository.register(
          fullName: 'علي أحمد',
          phone: '01009876543',
          email: 'ali@example.com',
          password: 'password123',
        );

        expect(user, isA<UserModel>());
        expect(user.id, 2);
        expect(user.fullName, 'علي أحمد');
        expect(mockHelper.adapter.calledPath(ApiConstants.register), true);
      });

      test('stores token after registration', () async {
        mockHelper.addRegisterResponse(token: 'reg_token');

        await repository.register(
          fullName: 'مستخدم جديد',
          phone: '01005555555',
          email: 'new@test.com',
          password: 'pass123',
        );

        expect(
          mockHelper.client.dio.options.headers['Authorization'],
          'Bearer reg_token',
        );
      });

      test('throws ApiException on error', () async {
        mockHelper.adapter.addResponse(ApiConstants.register, {}, statusCode: 400);

        try {
          await repository.register(
            fullName: 'خطأ',
            phone: '01000000000',
            email: 'err@test.com',
            password: 'pass',
          );
          fail('Expected ApiException was not thrown');
        } on ApiException {
          // Expected
        }
      });
    });

    group('getProfile', () {
      test('returns user data', () async {
        mockHelper.addProfileResponse();

        final user = await repository.getProfile();

        expect(user, isA<UserModel>());
        expect(user.fullName, 'أحمد محمد');
        expect(mockHelper.adapter.calledPath(ApiConstants.profile), true);
      });

      test('handles response with data wrapper', () async {
        mockHelper.adapter.addResponse(ApiConstants.profile, {
          'data': {
            'id': 5,
            'full_name': 'بيانات ملف',
            'phone': '01005555555',
            'email': 'profile@test.com',
          },
        });

        final user = await repository.getProfile();
        expect(user.id, 5);
        expect(user.fullName, 'بيانات ملف');
      });

      test('handles response as root user object', () async {
        mockHelper.adapter.addResponse(ApiConstants.profile, {
          'id': 7,
          'full_name': 'مباشر',
          'phone': '01007777777',
          'email': 'root@test.com',
        });

        final user = await repository.getProfile();
        expect(user.id, 7);
      });

      test('throws ApiException on error', () async {
        mockHelper.adapter.addResponse(ApiConstants.profile, {}, statusCode: 401);

        try {
          await repository.getProfile();
          fail('Expected ApiException was not thrown');
        } on ApiException {
          // Expected
        }
      });
    });

    group('updateProfile', () {
      test('updates and returns user', () async {
        mockHelper.addProfileResponse();

        final user = await repository.updateProfile(
          fullName: 'اسم محدث',
          phone: '01009999999',
        );

        expect(user, isA<UserModel>());
        expect(user.fullName, 'أحمد محمد');
        expect(mockHelper.adapter.calledPath(ApiConstants.profile), true);
      });

      test('throws ApiException on error', () async {
        mockHelper.adapter.addResponse(ApiConstants.profile, {}, statusCode: 400);

        try {
          await repository.updateProfile(fullName: 'خطأ');
          fail('Expected ApiException was not thrown');
        } on ApiException {
          // Expected
        }
      });
    });

    group('logout', () {
      test('calls logout endpoint and clears token', () async {
        await mockHelper.client.updateToken('some_token');
        mockHelper.addLogoutResponse();

        await repository.logout();

        expect(
          mockHelper.client.dio.options.headers.containsKey('Authorization'),
          false,
        );
      });

      test('clears token even if API fails', () async {
        await mockHelper.client.updateToken('some_token');

        await repository.logout();

        expect(
          mockHelper.client.dio.options.headers.containsKey('Authorization'),
          false,
        );
      });
    });
  });
}
