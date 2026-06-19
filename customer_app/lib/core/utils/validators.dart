import 'package:flutter/material.dart';
import '../constants/color_constants.dart';

class Validators {
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    final phone = value.trim();
    if (phone.length < 11) {
      return 'رقم الهاتف يجب أن يكون 11 رقمًا';
    }
    if (!RegExp(r'^01[0-9]{9}$').hasMatch(phone)) {
      return 'رقم هاتف غير صحيح';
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

  static String? validateConfirmPassword(String? password, String? confirm) {
    if (confirm == null || confirm.isEmpty) {
      return 'يرجى تأكيد كلمة المرور';
    }
    if (confirm != password) {
      return 'كلمة المرور غير متطابقة';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
      return 'البريد الإلكتروني غير صحيح';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }

  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رمز التأكيد';
    }
    if (value.length != 6) {
      return 'رمز التأكيد يجب أن يكون 6 أرقام';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'رمز التأكيد يجب أن يكون أرقامًا فقط';
    }
    return null;
  }
}

// Form field decoration helper
InputDecoration inputDecoration(String label, {String? hint, String? error, Widget? prefixIcon, Widget? suffixIcon}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    errorText: error,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.error),
    ),
  );
}
