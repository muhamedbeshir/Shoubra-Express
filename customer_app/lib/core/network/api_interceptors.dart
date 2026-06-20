import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_exception.dart';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  final Dio _refreshDio;
  bool _isRefreshing = false;

  AuthInterceptor()
      : _storage = const FlutterSecureStorage(),
        _refreshDio = Dio(
          BaseOptions(
            baseUrl: 'http://localhost:8000/api/v1',
            connectTimeout: const Duration(milliseconds: 10000),
            receiveTimeout: const Duration(milliseconds: 10000),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for no_auth requests
    if (options.headers['no_auth'] == 'true') {
      options.headers.remove('no_auth');
      handler.next(options);
      return;
    }

    // Add access token
    final token = await _storage.read(key: 'access_token');
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only attempt refresh for 401 errors
    if (err.response?.statusCode != 401) {
      final apiException = _handleDioException(err);
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: apiException,
          message: apiException.message,
        ),
      );
      return;
    }

    // Don't try to refresh if the failing request was itself a refresh call
    if (err.requestOptions.path.contains('/auth/refresh/')) {
      await _clearTokens();
      handler.reject(err);
      return;
    }

    // Avoid concurrent refresh attempts
    if (_isRefreshing) {
      handler.reject(err);
      return;
    }

    _isRefreshing = true;
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null || refreshToken.isEmpty) {
        await _clearTokens();
        handler.reject(err);
        return;
      }

      final response = await _refreshDio.post(
        '/auth/refresh/',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access'] as String;
        final newRefreshToken = response.data['refresh'] as String?;

        await _storage.write(key: 'access_token', value: newAccessToken);
        if (newRefreshToken != null) {
          await _storage.write(key: 'refresh_token', value: newRefreshToken);
        }

        // Retry the original request with new token
        err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final retryResponse = await Dio().fetch(err.requestOptions);
        handler.resolve(retryResponse);
        return;
      } else {
        await _clearTokens();
        handler.reject(err);
        return;
      }
    } catch (e) {
      await _clearTokens();
      handler.reject(err);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  ApiException _handleDioException(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          message: 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى',
        );
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode ?? 500;
        final message = err.response?.data?.toString() ?? 'حدث خطأ غير متوقع';
        if (statusCode == 400) {
          return BadRequestException(message: message);
        } else if (statusCode == 401) {
          return UnauthorizedException();
        } else if (statusCode == 404) {
          return NotFoundException(message: message);
        } else if (statusCode >= 500) {
          return ServerException(message: message);
        }
        return ApiException(message: message, statusCode: statusCode);
      case DioExceptionType.cancel:
        return const ApiException(message: 'تم إلغاء الطلب');
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      default:
        return const NetworkException(
          message: 'خطأ في الاتصال. يرجى التحقق من اتصال الإنترنت',
        );
    }
  }
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint('══════════════════════════════════════════════');
      debugPrint('API Request: ${options.method} ${options.path}');
      debugPrint('Headers: ${options.headers}');
      if (options.data != null) {
        debugPrint('Body: ${options.data}');
      }
      debugPrint('══════════════════════════════════════════════');
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint('══════════════════════════════════════════════');
      debugPrint('API Response: ${response.statusCode} ${response.requestOptions.path}');
      debugPrint('══════════════════════════════════════════════');
    }
    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint('══════════════════════════════════════════════');
      debugPrint('API Error: ${err.type} ${err.requestOptions.path}');
      debugPrint('Message: ${err.message}');
      if (err.response != null) {
        debugPrint('Status: ${err.response?.statusCode}');
      }
      debugPrint('══════════════════════════════════════════════');
    }
    handler.next(err);
  }
}
