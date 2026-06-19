class AppConstants {
  AppConstants._();

  static const String appName = 'شبرا إكسبرس';
  static const String appVersion = '1.0.0';
  static const String appNameEn = 'Shoubra Express';

  // Defaults
  static const double mobileWidth = 375.0;
  static const double maxMobileWidth = 430.0;
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 8.0;
  static const double modalRadius = 12.0;
  static const double bottomSheetRadius = 16.0;
  static const double pillRadius = 24.0;

  // Location
  static const int locationUpdateIntervalSeconds = 30;
  static const double defaultMaxDistanceKm = 5.0;

  // Order
  static const int orderAcceptanceTimeoutSeconds = 30;
  static const int orderPollIntervalSeconds = 10;

  // OTP
  static const int otpLength = 6;
  static const int otpResendTimeoutSeconds = 30;

  // Currency
  static const String currency = 'ج.م.';
  static const String currencyEn = 'EGP';

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String driverDataKey = 'driver_data';
  static const String languageKey = 'app_language';
  static const String isOnlineKey = 'is_online';

  // Timeouts
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;
}
