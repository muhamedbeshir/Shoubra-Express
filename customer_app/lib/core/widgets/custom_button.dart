import 'package:flutter/material.dart';
import '../constants/color_constants.dart';

/// A reusable button widget with multiple style variants.
///
/// Supports: primary, secondary, outline, text, and accent variants.
/// Includes loading state, disabled state, and optional icons.
///
/// Usage:
/// ```dart
/// CustomButton(
///   text: 'تسجيل الدخول',
///   onPressed: _onLogin,
///   type: ButtonType.primary,
///   size: ButtonSize.large,
///   isFullWidth: true,
///   isLoading: _isLoading,
/// )
/// ```
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.size = ButtonSize.large,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
    this.isOutline = false,
    this.icon,
    this.iconPosition = IconPosition.start,
    this.height,
    this.minWidth,
    this.padding,
    this.borderRadius = 12,
  });

  /// Button text label.
  final String text;

  /// Callback when button is pressed.
  final VoidCallback? onPressed;

  /// Visual style variant.
  final ButtonType type;

  /// Size preset.
  final ButtonSize size;

  /// Show a circular progress indicator instead of text.
  final bool isLoading;

  /// Disable the button (overridden when [isLoading] is true).
  final bool isDisabled;

  /// Expand to fill parent width.
  final bool isFullWidth;

  /// Use outline style (only applies to [ButtonType.primary]).
  final bool isOutline;

  /// Optional icon widget to show alongside text.
  final Widget? icon;

  /// Position of the icon relative to text.
  final IconPosition iconPosition;

  /// Explicit button height (overrides size default).
  final double? height;

  /// Minimum width when not full width.
  final double? minWidth;

  /// Custom padding override.
  final EdgeInsetsGeometry? padding;

  /// Border radius for all corners.
  final double borderRadius;

  bool get _isDisabled => isDisabled || isLoading || onPressed == null;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth ? double.infinity : minWidth,
      height: height ?? _getDefaultHeight(),
      child: _buildButton(context),
    );
  }

  Widget _buildButton(BuildContext context) {
    if (isOutline && type == ButtonType.primary) {
      return OutlinedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: _outlineStyle(),
        child: _buildChild(),
      );
    }

    switch (type) {
      case ButtonType.primary:
        return ElevatedButton(
          onPressed: _isDisabled ? null : onPressed,
          style: _primaryStyle(),
          child: _buildChild(),
        );
      case ButtonType.secondary:
        return ElevatedButton(
          onPressed: _isDisabled ? null : onPressed,
          style: _secondaryStyle(),
          child: _buildChild(),
        );
      case ButtonType.accent:
        return ElevatedButton(
          onPressed: _isDisabled ? null : onPressed,
          style: _accentStyle(),
          child: _buildChild(),
        );
      case ButtonType.outline:
        return OutlinedButton(
          onPressed: _isDisabled ? null : onPressed,
          style: _outlineStyle(),
          child: _buildChild(),
        );
      case ButtonType.text:
        return TextButton(
          onPressed: _isDisabled ? null : onPressed,
          style: _textStyle(),
          child: _buildChild(),
        );
    }
  }

  Widget _buildChild() {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            _getLoadingColor(),
          ),
        ),
      );
    }

    if (icon == null) {
      return Text(text, textAlign: TextAlign.center);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (iconPosition == IconPosition.start) ...[
            icon!,
            const SizedBox(width: 8),
            Text(text, textAlign: TextAlign.center),
          ] else ...[
            Text(text, textAlign: TextAlign.center),
            const SizedBox(width: 8),
            icon!,
          ],
        ],
      ),
    );
  }

  Color _getLoadingColor() {
    if (isOutline) return AppColors.primary;
    if (type == ButtonType.outline || type == ButtonType.text) {
      return AppColors.primary;
    }
    return Colors.white;
  }

  EdgeInsetsGeometry _getPadding() {
    if (padding != null) return padding!;
    switch (size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 12);
      case ButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
    }
  }

  double _getDefaultHeight() {
    switch (size) {
      case ButtonSize.small:
        return 36;
      case ButtonSize.medium:
        return 44;
      case ButtonSize.large:
        return 52;
    }
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case ButtonSize.small:
        return const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.3,
        );
      case ButtonSize.medium:
        return const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.3,
        );
      case ButtonSize.large:
        return const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.3,
        );
    }
  }

  ButtonStyle _primaryStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      disabledBackgroundColor: AppColors.border,
      disabledForegroundColor: AppColors.textMuted,
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      textStyle: _getTextStyle(),
    );
  }

  ButtonStyle _secondaryStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.secondary,
      foregroundColor: Colors.white,
      disabledBackgroundColor: AppColors.border,
      disabledForegroundColor: AppColors.textMuted,
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      textStyle: _getTextStyle(),
    );
  }

  ButtonStyle _accentStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.accent,
      foregroundColor: Colors.white,
      disabledBackgroundColor: AppColors.border,
      disabledForegroundColor: AppColors.textMuted,
      elevation: 0,
      shadowColor: Colors.transparent,
      padding: _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      textStyle: _getTextStyle(),
    );
  }

  ButtonStyle _outlineStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      disabledForegroundColor: AppColors.textMuted,
      side: BorderSide(
        color: _isDisabled ? AppColors.border : AppColors.primary,
        width: 1.5,
      ),
      padding: _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      textStyle: _getTextStyle().copyWith(color: AppColors.primary),
    );
  }

  ButtonStyle _textStyle() {
    return TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      disabledForegroundColor: AppColors.textMuted,
      padding: _getPadding(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      textStyle: _getTextStyle().copyWith(color: AppColors.primary),
    );
  }
}

/// Visual variants for [CustomButton].
enum ButtonType {
  primary,
  secondary,
  accent,
  outline,
  text,
}

/// Size presets for [CustomButton].
enum ButtonSize {
  small,
  medium,
  large,
}

/// Icon position relative to button text.
enum IconPosition {
  start,
  end,
}
