import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppFormatters {
  AppFormatters._();

  static final _currencyFormat = NumberFormat('#,##0', 'ar');
  static final _dateFormat = DateFormat('d MMMM yyyy', 'ar');
  static final _timeFormat = DateFormat('h:mm a', 'ar');
  static final _dateTimeFormat = DateFormat('d MMMM yyyy h:mm a', 'ar');

  static String formatCurrency(double amount) {
    final formatted = _currencyFormat.format(amount);
    return '$formatted ${AppConstants.currency}';
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }

  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }

  static String formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).toStringAsFixed(0)} م';
    }
    return '${km.toStringAsFixed(1)} كم';
  }

  static String formatDuration(Duration duration) {
    if (duration.inMinutes < 60) {
      return '${duration.inMinutes} دقائق';
    }
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (minutes == 0) {
      return '$hours ساعات';
    }
    return '$hours س $minutes د';
  }

  static String formatPhone(String phone) {
    if (phone.length == 11) {
      return '${phone.substring(0, 4)} ${phone.substring(4, 7)} ${phone.substring(7)}';
    }
    return phone;
  }

  static String formatRating(double rating) {
    return rating.toStringAsFixed(1);
  }

  static String formatPercentage(double value) {
    return '${value.toStringAsFixed(0)}%';
  }

  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inSeconds < 60) {
      return 'الآن';
    } else if (diff.inMinutes < 60) {
      return 'منذ ${diff.inMinutes} دقائق';
    } else if (diff.inHours < 24) {
      return 'منذ ${diff.inHours} ساعات';
    } else if (diff.inDays < 7) {
      return 'منذ ${diff.inDays} أيام';
    } else {
      return formatDate(dateTime);
    }
  }
}
