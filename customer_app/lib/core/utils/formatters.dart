class Formatters {
  Formatters._();

  /// Arabic digit mapping
  static const Map<String, String> _englishToArabicDigits = {
    '0': '٠',
    '1': '١',
    '2': '٢',
    '3': '٣',
    '4': '٤',
    '5': '٥',
    '6': '٦',
    '7': '٧',
    '8': '٨',
    '9': '٩',
  };

  /// Convert English digits to Arabic digits
  static String toArabicDigits(String input) {
    return input.split('').map((char) {
      return _englishToArabicDigits[char] ?? char;
    }).join();
  }

  /// Format price with currency symbol
  static String formatPrice(double price, {bool withSymbol = true, bool useArabicDigits = true}) {
    final formatted = price.toStringAsFixed(2);
    final parts = formatted.split('.');
    final integerPart = _addThousandSeparator(parts[0]);
    final decimalPart = parts[1];

    String result = '$integerPart.$decimalPart';

    if (useArabicDigits) {
      result = toArabicDigits(result);
    }

    if (withSymbol) {
      result = '$result ج.م.';
    }

    return result;
  }

  /// Format price without trailing zeros (e.g., 25.00 -> 25)
  static String formatPriceCompact(double price, {bool withSymbol = true, bool useArabicDigits = true}) {
    String formatted;
    if (price == price.roundToDouble()) {
      formatted = price.toInt().toString();
    } else {
      formatted = price.toStringAsFixed(2);
    }

    if (useArabicDigits) {
      formatted = toArabicDigits(formatted);
    }

    if (withSymbol) {
      formatted = '$formatted ج.م.';
    }

    return formatted;
  }

  /// Format discount percentage
  static String formatDiscount(double discount, {bool useArabicDigits = true}) {
    final formatted = '${discount.round()}%';
    if (useArabicDigits) {
      return toArabicDigits(formatted);
    }
    return formatted;
  }

  /// Format quantity
  static String formatQuantity(int quantity, {bool useArabicDigits = true}) {
    final formatted = quantity.toString();
    if (useArabicDigits) {
      return toArabicDigits(formatted);
    }
    return formatted;
  }

  /// Format date to display format (yyyy/MM/dd)
  static String formatDate(DateTime date, {bool useArabicDigits = true}) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    String formatted = '$y/$m/$d';
    if (useArabicDigits) {
      formatted = toArabicDigits(formatted);
    }
    return formatted;
  }

  /// Format date with time
  static String formatDateTime(DateTime date, {bool useArabicDigits = true}) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    String formatted = '$y/$m/$d $h:$min';
    if (useArabicDigits) {
      formatted = toArabicDigits(formatted);
    }
    return formatted;
  }

  /// Format time only (HH:mm)
  static String formatTime(DateTime date, {bool useArabicDigits = true}) {
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    String formatted = '$h:$min';
    if (useArabicDigits) {
      formatted = toArabicDigits(formatted);
    }
    return formatted;
  }

  /// Format relative time (e.g., "منذ 5 دقائق", "منذ ساعتين")
  static String formatRelativeTime(DateTime dateTime, {bool useArabicDigits = true}) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      final label = minutes == 1 ? 'دقيقة' : 'دقائق';
      String result = 'منذ $minutes $label';
      if (useArabicDigits) result = toArabicDigits(result);
      return result;
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      final label = hours == 1 ? 'ساعة' : 'ساعات';
      String result = 'منذ $hours $label';
      if (useArabicDigits) result = toArabicDigits(result);
      return result;
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      final label = days == 1 ? 'يوم' : 'أيام';
      String result = 'منذ $days $label';
      if (useArabicDigits) result = toArabicDigits(result);
      return result;
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      final label = weeks == 1 ? 'أسبوع' : 'أسابيع';
      String result = 'منذ $weeks $label';
      if (useArabicDigits) result = toArabicDigits(result);
      return result;
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      final label = months == 1 ? 'شهر' : 'أشهر';
      String result = 'منذ $months $label';
      if (useArabicDigits) result = toArabicDigits(result);
      return result;
    } else {
      return formatDate(dateTime);
    }
  }

  /// Format order status
  static String formatOrderStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'قيد الانتظار';
      case 'confirmed':
        return 'تم التأكيد';
      case 'processing':
        return 'قيد التحضير';
      case 'shipped':
        return 'تم الشحن';
      case 'out_for_delivery':
        return 'خرج للتوصيل';
      case 'delivered':
        return 'تم التوصيل';
      case 'cancelled':
        return 'ملغي';
      case 'refunded':
        return 'تم الاسترداد';
      case 'returned':
        return 'مرتجع';
      default:
        return status;
    }
  }

  /// Format payment method
  static String formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'الدفع عند الاستلام';
      case 'card':
        return 'بطاقة ائتمان';
      case 'wallet':
        return 'المحفظة';
      case 'vodafone_cash':
        return 'فودافون كاش';
      case 'instapay':
        return 'إنستاباي';
      default:
        return method;
    }
  }

  /// Format phone number for display
  static String formatPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.length == 11 && cleaned.startsWith('01')) {
      return '${cleaned.substring(0, 4)} ${cleaned.substring(4, 7)} ${cleaned.substring(7)}';
    }
    return phone;
  }

  /// Format delivery time range
  static String formatDeliveryTime(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours > 0) {
      return '${hours}س $remainingMinutesد';
    }
    return '${minutes}د';
  }

  /// Format distance
  static String formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).round()} م';
    }
    return '${km.toStringAsFixed(1)} كم';
  }

  /// Format rating
  static String formatRating(double rating) {
    return rating.toStringAsFixed(1);
  }

  /// Truncate text with ellipsis
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Format weight
  static String formatWeight(double grams) {
    if (grams >= 1000) {
      return '${(grams / 1000).toStringAsFixed(1)} كجم';
    }
    return '${grams.round()} جم';
  }

  // Private helpers

  /// Alias for toArabicDigits - convert English digits to Arabic
  static String toArabicNumbers(String input) {
    return toArabicDigits(input);
  }

  /// Simple price formatting without currency symbol
  static String formatPriceSimple(double price) {
    return '${price.toStringAsFixed(0)} ج.م.';
  }

  static String _addThousandSeparator(String number) {
    final buffer = StringBuffer();
    for (int i = 0; i < number.length; i++) {
      if (i > 0 && (number.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(number[i]);
    }
    return buffer.toString();
  }
}
