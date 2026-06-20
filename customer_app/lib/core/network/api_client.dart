import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import 'api_interceptors.dart';
import 'api_exception.dart';
import 'connectivity_service.dart';

class ApiClient {
  static final ConnectivityService connectivityService = ConnectivityService();

  static ApiClient? _instance;
  late final Dio _dio;

  ApiClient._() {
    _dio = _createDio();
    connectivityService.initialize();
  }

  /// Returns the singleton instance.
  factory ApiClient() => instance;

  /// Initialize the singleton instance
  static ApiClient get instance {
    _instance ??= ApiClient._();
    return _instance!;
  }

  /// Initialize with custom options
  static ApiClient init({
    bool enableCache = false,
  }) {
    _instance = ApiClient._();
    return _instance!;
  }

  /// Create Dio instance with interceptors
  Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: 15000),
        receiveTimeout: const Duration(milliseconds: 15000),
        sendTimeout: const Duration(milliseconds: 15000),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Accept-Language': 'ar',
        },
        responseType: ResponseType.json,
        validateStatus: (status) {
          return status != null && status >= 200 && status < 500;
        },
      ),
    );

    // Add interceptors
    dio.interceptors.addAll([
      AuthInterceptor(),
      if (kDebugMode) LoggingInterceptor(),
    ]);

    return dio;
  }

  /// Get the Dio instance
  Dio get dio => _dio;

  // ──────────────────────────────────────────────
  // Internal: manage auth header per-request
  // ──────────────────────────────────────────────

  /// Prepare options – when [withAuth] is false we temporarily strip the
  /// Authorization header so that the [AuthInterceptor] will not attach a
  /// token. The header on the underlying Dio instance is never touched.
  Options _resolveOptions({Options? options, bool withAuth = true}) {
    if (withAuth) return options ?? Options();
    // Merge extra headers that skip the token.
    final extraHeaders = <String, dynamic>{'no_auth': 'true'};
    if (options?.headers != null) {
      extraHeaders.addAll(options!.headers!);
    }
    return Options(headers: extraHeaders);
  }

  // ──────────────────────────────────────────────
  // HTTP Methods
  // ──────────────────────────────────────────────

  /// GET request
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool withAuth = true,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: _resolveOptions(options: options, withAuth: withAuth),
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// POST request
  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool withAuth = true,
    void Function(int, int)? onSendProgress,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _resolveOptions(options: options, withAuth: withAuth),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool withAuth = true,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _resolveOptions(options: options, withAuth: withAuth),
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PATCH request
  Future<dynamic> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool withAuth = true,
  }) async {
    try {
      final response = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _resolveOptions(options: options, withAuth: withAuth),
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool withAuth = true,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _resolveOptions(options: options, withAuth: withAuth),
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Upload file(s)
  Future<dynamic> upload(
    String path, {
    required List<MapEntry<String, MultipartFile>> files,
    Map<String, dynamic>? data,
    Options? options,
    CancelToken? cancelToken,
    bool withAuth = true,
    void Function(int, int)? onSendProgress,
  }) async {
    try {
      final formData = FormData();
      for (final file in files) {
        formData.files.add(file);
      }
      if (data != null) {
        for (final entry in data.entries) {
          formData.fields.add(MapEntry(entry.key, entry.value.toString()));
        }
      }

      final response = await _dio.post(
        path,
        data: formData,
        options: _resolveOptions(
          options: options ?? Options(contentType: 'multipart/form-data'),
          withAuth: withAuth,
        ),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Download file
  Future<dynamic> download(
    String url, {
    required String savePath,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool withAuth = true,
    void Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.download(
        url,
        savePath,
        queryParameters: queryParameters,
        options: _resolveOptions(withAuth: withAuth),
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ──────────────────────────────────────────────
  // Error Handling
  // ──────────────────────────────────────────────

  ApiException _handleError(DioException e) {
    if (e.error is ApiException) {
      return e.error as ApiException;
    }
    return ApiException(
      message: e.message ?? 'حدث خطأ غير متوقع',
      statusCode: e.response?.statusCode,
      data: e.response?.data,
    );
  }

  // ──────────────────────────────────────────────
  // Cache Control
  // ──────────────────────────────────────────────

  void clearCache() {
    // Implement cache clearing if cache is enabled
  }

  /// Update auth token
  Future<void> updateToken(String token) async {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Clear auth token
  Future<void> clearToken() async {
    _dio.options.headers.remove('Authorization');
  }

  /// Set locale
  void setLocale(String locale) {
    _dio.options.headers['Accept-Language'] = locale;
  }

  /// Dispose
  void dispose() {
    connectivityService.dispose();
    _dio.close();
    _instance = null;
  }
}
