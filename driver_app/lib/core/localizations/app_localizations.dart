import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('ar', 'AE'),
    Locale('en', 'US'),
  ];

  // Common strings
  String get appName => locale.languageCode == 'ar' ? 'شبرا إكسبرس' : 'Shoubra Express';
  String get driverApp => locale.languageCode == 'ar' ? 'تطبيق السائقين' : 'Driver App';
  String get login => locale.languageCode == 'ar' ? 'تسجيل الدخول' : 'Login';
  String get logout => locale.languageCode == 'ar' ? 'تسجيل الخروج' : 'Logout';
  String get confirm => locale.languageCode == 'ar' ? 'تأكيد' : 'Confirm';
  String get cancel => locale.languageCode == 'ar' ? 'إلغاء' : 'Cancel';
  String get save => locale.languageCode == 'ar' ? 'حفظ' : 'Save';
  String get loading => locale.languageCode == 'ar' ? 'جاري التحميل...' : 'Loading...';
  String get errorOccurred => locale.languageCode == 'ar' ? 'حدث خطأ' : 'Error Occurred';
  String get retry => locale.languageCode == 'ar' ? 'إعادة المحاولة' : 'Retry';
  String get noInternet => locale.languageCode == 'ar' ? 'لا يوجد اتصال بالإنترنت' : 'No Internet Connection';
  String get success => locale.languageCode == 'ar' ? 'تم بنجاح' : 'Success';
  String get noData => locale.languageCode == 'ar' ? 'لا توجد بيانات' : 'No Data';

  // Auth
  String get driverLogin => locale.languageCode == 'ar' ? 'تسجيل دخول السائق' : 'Driver Login';
  String get enterCredentials => locale.languageCode == 'ar' ? 'أدخل بياناتك للبدء' : 'Enter your credentials';
  String get phoneNumber => locale.languageCode == 'ar' ? 'رقم الهاتف' : 'Phone Number';
  String get password => locale.languageCode == 'ar' ? 'كلمة المرور' : 'Password';
  String get otpVerification => locale.languageCode == 'ar' ? 'رمز التحقق' : 'OTP Verification';
  String get enterOtp => locale.languageCode == 'ar' ? 'أدخل الرمز المكون من 6 أرقام' : 'Enter the 6-digit code';
  String get resendCode => locale.languageCode == 'ar' ? 'إعادة إرسال الرمز' : 'Resend Code';
  String get didntReceiveCode => locale.languageCode == 'ar' ? 'لم يصلك الرمز؟' : "Didn't receive the code?";
  String get loginWithOtp => locale.languageCode == 'ar' ? 'تسجيل الدخول باستخدام الرمز' : 'Login with OTP';

  // Online/Offline
  String get online => locale.languageCode == 'ar' ? 'متصل' : 'Online';
  String get offline => locale.languageCode == 'ar' ? 'غير متصل' : 'Offline';
  String get onlineNow => locale.languageCode == 'ar' ? 'متصل الآن' : 'Online Now';
  String get startDeliveries => locale.languageCode == 'ar' ? 'بدء التوصيلات' : 'Start Deliveries';
  String get stopDeliveries => locale.languageCode == 'ar' ? 'إيقاف التوصيلات' : 'Stop Deliveries';

  // Stats
  String get rating => locale.languageCode == 'ar' ? 'التقييم' : 'Rating';
  String get completedOrders => locale.languageCode == 'ar' ? 'طلبات مكتملة' : 'Completed Orders';
  String get hoursWorked => locale.languageCode == 'ar' ? 'ساعات التشغيل' : 'Hours Worked';
  String get todayEarnings => locale.languageCode == 'ar' ? 'أرباح اليوم' : "Today's Earnings";

  // Orders
  String get incomingOrders => locale.languageCode == 'ar' ? 'الطلبات الواردة' : 'Incoming Orders';
  String get orderDetails => locale.languageCode == 'ar' ? 'تفاصيل الطلب' : 'Order Details';
  String get accept => locale.languageCode == 'ar' ? 'قبول' : 'Accept';
  String get decline => locale.languageCode == 'ar' ? 'رفض' : 'Decline';
  String get startDelivery => locale.languageCode == 'ar' ? 'بدء التوصيل' : 'Start Delivery';
  String get confirmDelivery => locale.languageCode == 'ar' ? 'تأكيد التوصيل' : 'Confirm Delivery';
  String get delivered => locale.languageCode == 'ar' ? 'تم التوصيل' : 'Delivered';
  String get pickupOrder => locale.languageCode == 'ar' ? 'استلام الطلب' : 'Pickup Order';
  String get newOrder => locale.languageCode == 'ar' ? 'جديد' : 'New';
  String get noNewOrders => locale.languageCode == 'ar' ? 'لا توجد طلبات جديدة' : 'No New Orders';

  // Navigation
  String get navigateTo => locale.languageCode == 'ar' ? 'التوصيل إلى' : 'Navigate to';
  String get distance => locale.languageCode == 'ar' ? 'المسافة' : 'Distance';
  String get eta => locale.languageCode == 'ar' ? 'الوقت المتوقع' : 'ETA';
  String get from => locale.languageCode == 'ar' ? 'من' : 'From';
  String get destination => locale.languageCode == 'ar' ? 'وجهة التوصيل' : 'Destination';

  // Earnings
  String get earnings => locale.languageCode == 'ar' ? 'أرباحي' : 'Earnings';
  String get today => locale.languageCode == 'ar' ? 'اليوم' : 'Today';
  String get week => locale.languageCode == 'ar' ? 'هذا الأسبوع' : 'This Week';
  String get month => locale.languageCode == 'ar' ? 'هذا الشهر' : 'This Month';
  String get totalEarnings => locale.languageCode == 'ar' ? 'إجمالي الفترة' : 'Total Earnings';
  String get tips => locale.languageCode == 'ar' ? 'الإكراميات' : 'Tips';
  String get deliveries => locale.languageCode == 'ar' ? 'طلبات' : 'Deliveries';
  String get km => locale.languageCode == 'ar' ? 'كم' : 'km';
  String get hours => locale.languageCode == 'ar' ? 'ساعات' : 'Hours';

  // Wallet
  String get wallet => locale.languageCode == 'ar' ? 'المحفظة' : 'Wallet';
  String get currentBalance => locale.languageCode == 'ar' ? 'الرصيد الحالي' : 'Current Balance';
  String get withdraw => locale.languageCode == 'ar' ? 'سحب الرصيد' : 'Withdraw';
  String get transactionHistory => locale.languageCode == 'ar' ? 'سجل المعاملات' : 'Transaction History';
  String get withdrawAmount => locale.languageCode == 'ar' ? 'مبلغ السحب' : 'Withdraw Amount';
  String get paymentMethod => locale.languageCode == 'ar' ? 'طريقة الدفع' : 'Payment Method';
  String get confirmWithdraw => locale.languageCode == 'ar' ? 'تأكيد السحب' : 'Confirm Withdraw';

  // Profile
  String get profile => locale.languageCode == 'ar' ? 'الملف الشخصي' : 'Profile';
  String get editProfile => locale.languageCode == 'ar' ? 'تعديل البيانات' : 'Edit Profile';
  String get documents => locale.languageCode == 'ar' ? 'المستندات' : 'Documents';
  String get performance => locale.languageCode == 'ar' ? 'أدائي' : 'Performance';
  String get settings => locale.languageCode == 'ar' ? 'الإعدادات' : 'Settings';
  String get support => locale.languageCode == 'ar' ? 'مركز المساعدة' : 'Support Center';
  String get about => locale.languageCode == 'ar' ? 'حول' : 'About';
  String get version => locale.languageCode == 'ar' ? 'الإصدار' : 'Version';
  String get language => locale.languageCode == 'ar' ? 'اللغة' : 'Language';
  String get privacyPolicy => locale.languageCode == 'ar' ? 'سياسة الخصوصية' : 'Privacy Policy';
  String get changePassword => locale.languageCode == 'ar' ? 'تغيير كلمة المرور' : 'Change Password';
  String get deliveryArea => locale.languageCode == 'ar' ? 'منطقة التوصيل' : 'Delivery Area';
  String get maxDistance => locale.languageCode == 'ar' ? 'أقصى مسافة توصيل' : 'Max Delivery Distance';
  String get workingHours => locale.languageCode == 'ar' ? 'أوقات العمل' : 'Working Hours';

  // Notifications
  String get notifications => locale.languageCode == 'ar' ? 'الإشعارات' : 'Notifications';
  String get newOrderNotifications => locale.languageCode == 'ar' ? 'إشعارات الطلبات الجديدة' : 'New Order Notifications';
  String get paymentAlerts => locale.languageCode == 'ar' ? 'إشعارات الدفع' : 'Payment Alerts';
  String get systemMessages => locale.languageCode == 'ar' ? 'رسائل النظام' : 'System Messages';

  // Performance
  String get acceptanceRate => locale.languageCode == 'ar' ? 'نسبة القبول' : 'Acceptance Rate';
  String get completionRate => locale.languageCode == 'ar' ? 'نسبة الإنجاز' : 'Completion Rate';
  String get onTimeRate => locale.languageCode == 'ar' ? 'نسبة الالتزام بالمواعيد' : 'On-Time Rate';
  String get responseTime => locale.languageCode == 'ar' ? 'وقت الاستجابة' : 'Response Time';
  String get ratingBreakdown => locale.languageCode == 'ar' ? 'توزيع التقييمات' : 'Rating Breakdown';
  String get recentReviews => locale.languageCode == 'ar' ? 'آخر التقييمات' : 'Recent Reviews';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
