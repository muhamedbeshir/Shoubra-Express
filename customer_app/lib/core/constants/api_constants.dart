class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://10.0.2.2:8000/api/v1/';

  // Auth
  static const String login = 'auth/login/';
  static const String register = 'auth/register/';
  static const String logout = 'auth/logout/';
  static const String otpRequest = 'auth/otp/request/';
  static const String otpVerify = 'auth/otp/verify/';
  static const String profile = 'auth/profile/';
  static const String changePassword = 'auth/change-password/';

  // Stores
  static const String stores = 'stores/';

  // Products
  static const String products = 'products/';
  static const String categories = 'products/categories/';

  // Cart
  static const String cart = 'cart/';
  static const String cartAdd = 'cart/add/';
  static const String cartClear = 'cart/clear/';

  // Orders
  static const String orders = 'orders/';
  static const String orderCreate = 'orders/create/';

  // Addresses
  static const String addresses = 'addresses/';

  // Payments
  static const String wallet = 'payments/wallet/';
  static const String walletDeposit = 'payments/wallet/deposit/';
  static const String walletWithdraw = 'payments/wallet/withdraw/';
  static const String walletTransactions = 'payments/wallet/transactions/';
  static const String paymentMethods = 'payments/methods/';

  // Coupons
  static const String coupons = 'coupons/';
  static const String myCoupons = 'coupons/my-coupons/';

  // Notifications
  static const String notifications = 'notifications/';

  // CMS
  static const String banners = 'cms/banners/';
}
