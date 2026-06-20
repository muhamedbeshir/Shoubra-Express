import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/custom_button.dart';

/// OTP verification screen.
///
/// Displays a phone icon, the message "تم إرسال رمز مكون من 6 أرقام إلى ...",
/// 6 OTP input fields, a confirmation button, resend timer, and
/// a "تغيير رقم الهاتف" link.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );
  bool _isLoading = false;
  bool _isResending = false;

  // Resend timer
  int _resendSeconds = 30;
  Timer? _resendTimer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _otpFocusNodes) {
      node.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _canResend = false;
    _resendSeconds = 30;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 1) {
        timer.cancel();
        if (mounted) {
          setState(() {
            _canResend = true;
            _resendSeconds = 0;
          });
        }
      } else {
        if (mounted) {
          setState(() => _resendSeconds--);
        }
      }
    });
  }

  String get _otpCode {
    return _otpControllers.map((c) => c.text).join();
  }

  bool get _isOtpComplete => _otpCode.length == 6;

  void _onOtpChanged(String value, int index) {
    // Handle pasted multi-digit value
    if (value.length > 1) {
      final digits = value.split('');
      for (int i = 0; i < digits.length && index + i < 6; i++) {
        _otpControllers[index + i].text = digits[i];
        if (index + i < 5) {
          _otpFocusNodes[index + i + 1].requestFocus();
        }
      }
      setState(() {});
      if (_isOtpComplete) {
        _onVerify();
      }
      return;
    }

    // Move to next field when a digit is entered
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    }

    // Auto-submit when all 6 digits are entered
    if (_isOtpComplete) {
      _onVerify();
    }

    setState(() {});
  }

  // ignore: unused_element
  void _onOtpBackspace(int index) {
    if (index > 0 && _otpControllers[index].text.isEmpty) {
      _otpFocusNodes[index - 1].requestFocus();
    }
  }

  // ignore: unused_element

  Future<void> _onVerify() async {
    if (!_isOtpComplete) {
      _showError('يرجى إدخال رمز التأكيد كاملاً');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // TODO: Implement actual OTP verification API call
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      // Navigate to location permission after successful verification
      context.go('/location-permission');
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onResend() async {
    if (!_canResend || _isResending) return;

    setState(() => _isResending = true);

    try {
      // TODO: Implement actual resend OTP API call
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      // Clear OTP fields
      for (final controller in _otpControllers) {
        controller.clear();
      }
      _otpFocusNodes[0].requestFocus();
      _startResendTimer();

      _showSuccess('تم إعادة إرسال الرمز بنجاح');
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _onChangePhone() {
    context.pop();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: size.height * 0.08),
              // Phone icon in light teal circle
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFCCFBF1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.phone_android_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 28),
              // Title
              const Text(
                'أدخل رمز التأكيد',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              // Description
              Text(
                'تم إرسال رمز مكون من 6 أرقام إلى +20 1XX XXX XXXX',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: size.height * 0.05),
              // OTP input fields
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (index) {
                    return _buildOtpField(index);
                  }),
                ),
              ),
              SizedBox(height: size.height * 0.04),
              // Verify button
              CustomButton(
                text: 'تأكيد',
                onPressed: _onVerify,
                type: ButtonType.primary,
                size: ButtonSize.large,
                isFullWidth: true,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 24),
              // Resend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_canResend)
                    GestureDetector(
                      onTap: _onResend,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isResending)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          else
                            const Icon(
                              Icons.refresh_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          const SizedBox(width: 6),
                          const Text(
                            'إعادة إرسال الرمز',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'إعادة إرسال الرمز ($_resendSeconds)',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              // Change phone number link
              TextButton.icon(
                onPressed: _onChangePhone,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                label: Text(
                  'تغيير رقم الهاتف',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.04),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOtpField(int index) {
    final isFilled = _otpControllers[index].text.isNotEmpty;
    final isFocused = _otpFocusNodes[index].hasFocus;

    return Container(
      width: 48,
      height: 56,
      decoration: BoxDecoration(
        color: isFilled ? const Color(0xFFCCFBF1) : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFocused
              ? AppColors.primary
              : isFilled
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.border,
          width: isFocused ? 2 : 1.5,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _otpFocusNodes[index],
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLength: 1,
        style: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 0,
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 0,
            vertical: 12,
          ),
        ),
        onChanged: (value) => _onOtpChanged(value, index),
      ),
    );
  }
}
