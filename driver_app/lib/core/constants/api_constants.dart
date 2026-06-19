class ApiConstants {
  ApiConstants._();

  static const String baseUrl = '/api/v1/';

  // Auth
  static const String login = 'auth/login/';
  static const String otpRequest = 'auth/otp/request/';
  static const String otpVerify = 'auth/otp/verify/';
  static const String logout = 'auth/logout/';
  static const String profile = 'auth/profile/';

  // Drivers
  static const String driverProfile = 'drivers/profile/';
  static const String driverOnline = 'drivers/online/';
  static const String driverOffline = 'drivers/offline/';
  static const String driverLocation = 'drivers/location/';
  static const String driverAvailable = 'drivers/available/';

  // Orders
  static const String orders = 'orders/';
  static String orderStatus(int id) => 'orders/$id/status/';

  // Notifications
  static const String notifications = 'notifications/';
  static String notificationRead(int id) => 'notifications/$id/read/';

  // Payments
  static const String wallet = 'payments/wallet/';
  static const String walletTransactions = 'payments/wallet/transactions/';
}
