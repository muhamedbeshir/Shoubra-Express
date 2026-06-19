class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'شبرا إكسبرس';
  static const String appVersion = '1.0.0';

  // Layout
  static const double mobileMinWidth = 375.0;
  static const double mobileMaxWidth = 430.0;

  // Timing
  static const int splashDuration = 2500;
  static const int otpResendTimer = 30;
  static const int searchDebounceMs = 500;
  static const int defaultPageSize = 20;

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String onboardingKey = 'onboarding_complete';

  // Currency
  static const String currency = 'ج.م.';
  static const String currencySymbol = 'ج.م';

  // Maps
  static const double defaultLat = 30.0722;
  static const double defaultLng = 31.2890;
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}
