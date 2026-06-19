class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

class NetworkException extends ApiException {
  NetworkException({String? message})
      : super(message: message ?? 'لا يوجد اتصال بالإنترنت');
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({String? message})
      : super(message: message ?? 'انتهت الجلسة، يرجى تسجيل الدخول مجدداً', statusCode: 401);
}

class NotFoundException extends ApiException {
  NotFoundException({String? message})
      : super(message: message ?? 'العنصر غير موجود', statusCode: 404);
}

class ServerException extends ApiException {
  ServerException({String? message})
      : super(message: message ?? 'خطأ في الخادم', statusCode: 500);
}

class ValidationException extends ApiException {
  final Map<String, List<String>>? errors;

  ValidationException({String? message, this.errors})
      : super(message: message ?? 'خطأ في البيانات المدخلة', statusCode: 422);
}
