import 'package:flutter/material.dart';
import '../constants/color_constants.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final StatusBadgeType type;
  final double fontSize;
  final EdgeInsetsGeometry? padding;

  const StatusBadge({
    super.key,
    required this.text,
    this.type = StatusBadgeType.default_,
    this.fontSize = 12,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData? icon) = switch (type) {
      StatusBadgeType.success => (AppColors.success.withValues(alpha: 0.15), AppColors.success, Icons.check_circle),
      StatusBadgeType.warning => (AppColors.warning.withValues(alpha: 0.15), AppColors.warning, Icons.warning_amber_rounded),
      StatusBadgeType.error => (AppColors.error.withValues(alpha: 0.15), AppColors.error, Icons.cancel),
      StatusBadgeType.info => (AppColors.info.withValues(alpha: 0.15), AppColors.info, Icons.info_outline),
      StatusBadgeType.pending => (AppColors.warning.withValues(alpha: 0.15), AppColors.warning, Icons.schedule),
      StatusBadgeType.new_ => (AppColors.accent.withValues(alpha: 0.15), AppColors.accent, Icons.fiber_new),
      StatusBadgeType.active => (AppColors.success.withValues(alpha: 0.15), AppColors.success, Icons.circle),
      StatusBadgeType.verified => (AppColors.success.withValues(alpha: 0.15), AppColors.success, Icons.verified),
      StatusBadgeType.default_ => (AppColors.border, AppColors.textSecondary, null),
    };

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

enum StatusBadgeType {
  success,
  warning,
  error,
  info,
  pending,
  new_,
  active,
  verified,
  default_,
}
