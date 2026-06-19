import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_exception.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.headers['no_auth'] == 'true') {
      options.headers.remove('no_auth');
      handler.next(options);
      return;
    }
    // Token will be injected by the auth provider
    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Token expired - should trigger logout
      handler.reject(err);
      return;
    }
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
      debugPrint('🌐 API Request: ${options.method} ${options.path}');
      debugPrint('📋 Headers: ${options.headers}');
      if (options.data != null) {
        debugPrint('📦 Body: ${options.data}');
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
      debugPrint('✅ API Response: ${response.statusCode} ${response.requestOptions.path}');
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
      debugPrint('❌ API Error: ${err.type} ${err.requestOptions.path}');
      debugPrint('📋 Message: ${err.message}');
      if (err.response != null) {
        debugPrint('📋 Status: ${err.response?.statusCode}');
      }
      debugPrint('══════════════════════════════════════════════');
    }
    handler.next(err);
  }
}
