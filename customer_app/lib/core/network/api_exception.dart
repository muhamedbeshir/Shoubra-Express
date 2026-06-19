class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    this.message = 'حدث خطأ غير متوقع',
    this.statusCode,
    this.data,
  });

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException()
      : super(
          message: 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى',
          statusCode: 401,
        );
}

class NotFoundException extends ApiException {
  const NotFoundException({super.message = 'العنصر غير موجود'})
      : super(statusCode: 404);
}

class BadRequestException extends ApiException {
  const BadRequestException({super.message = 'بيانات غير صحيحة'})
      : super(statusCode: 400);
}

class ServerException extends ApiException {
  const ServerException({super.message = 'خطأ في الخادم. يرجى المحاولة لاحقاً'})
      : super(statusCode: 500);
}

class NetworkException extends ApiException {
  const NetworkException({super.message = 'خطأ في الاتصال بالإنترنت'});
}
