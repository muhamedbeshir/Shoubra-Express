class AppValidators {
  AppValidators._();

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length < 10) {
      return 'رقم الهاتف غير صحيح';
    }
    if (!RegExp(r'^01[0-9]{9}$').hasMatch(cleaned)) {
      return 'رقم الهاتف يجب أن يبدأ بـ 01 ويتكون من 11 رقم';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال الاسم';
    }
    if (value.length < 2) {
      return 'الاسم قصير جداً';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return null;
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال المبلغ';
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'المبلغ غير صحيح';
    }
    if (amount > 100000) {
      return 'المبلغ كبير جداً';
    }
    return null;
  }

  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رمز التحقق';
    }
    if (value.length < 6) {
      return 'رمز التحقق يجب أن يكون 6 أرقام';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'رمز التحقق غير صحيح';
    }
    return null;
  }
}
