import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';

/// Location permission screen.
///
/// Shows a map placeholder, allows the user to:
/// - Enable location services ("السماح بالموقع")
/// - Use current location ("استخدام الموقع الحالي")
/// - Manually enter an address via search bar
class LocationPermissionScreen extends ConsumerStatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  ConsumerState<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState
    extends ConsumerState<LocationPermissionScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _isLoading = false;
  bool _isLocationEnabled = false;
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onAllowLocation() async {
    setState(() => _isLoading = true);

    try {
      // TODO: Implement actual location permission request
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      setState(() => _isLocationEnabled = true);
      _showSuccess('تم تفعيل الموقع بنجاح');

      // Navigate to home screen
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      _showError('فشل في الحصول على الموقع. يرجى المحاولة مرة أخرى.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onUseCurrentLocation() async {
    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      _showSuccess('تم تحديد موقعك الحالي');
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      _showError('فشل في تحديد موقعك الحالي');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onManualAddress() {
    _searchFocusNode.requestFocus();
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) return;
    setState(() => _isSearching = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _isSearching = false);
    });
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
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                  const Text(
                    'تحديد العنوان',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: CustomTextField(
                label: 'البحث',
                controller: _searchController,
                focusNode: _searchFocusNode,
                hintText: 'ابحث عن عنوان',
                prefixIcon: Icon(
                  _isSearching
                      ? Icons.hourglass_top_rounded
                      : Icons.search_rounded,
                  size: 22,
                  color: AppColors.textMuted,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                onChanged: (value) {
                  setState(() {});
                  if (value.length >= 3) {
                    _onSearch(value);
                  }
                },
                textInputAction: TextInputAction.search,
                onSubmitted: _onSearch,
              ),
            ),
            // Map area
            Expanded(
              child: Stack(
                children: [
                  // Map placeholder
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: AppColors.borderLight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.map_outlined,
                          size: 80,
                          color: AppColors.textMuted.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'خريطة الموقع',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted.withValues(alpha: 0.7),
                          ),
                        ),
                        Text(
                          'سيتم عرض الخريطة هنا',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Pin icon in center
                  Positioned(
                    top: size.height * 0.38,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Column(
                        children: [
                          // Pin shadow
                          Container(
                            width: 24,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.15),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Icon(
                            Icons.location_on_rounded,
                            size: 48,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom action sheet
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Allow location button
                      CustomButton(
                        text: 'السماح بالموقع',
                        onPressed: _onAllowLocation,
                        type: ButtonType.primary,
                        size: ButtonSize.large,
                        isFullWidth: true,
                        icon: const Icon(
                          Icons.my_location_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
                        iconPosition: IconPosition.start,
                        isLoading: _isLoading && !_isLocationEnabled,
                      ),
                      const SizedBox(height: 12),
                      // Use current location button
                      CustomButton(
                        text: 'استخدام الموقع الحالي',
                        onPressed: _onUseCurrentLocation,
                        type: ButtonType.outline,
                        size: ButtonSize.large,
                        isFullWidth: true,
                        icon: const Icon(
                          Icons.gps_fixed_rounded,
                          size: 22,
                          color: AppColors.primary,
                        ),
                        iconPosition: IconPosition.start,
                        isLoading: _isLoading && _isLocationEnabled,
                      ),
                      const SizedBox(height: 16),
                      // Manual address entry
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'أو أدخل العنوان يدويًا',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: _onManualAddress,
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'من هنا',
                                  style: TextStyle(
                                    fontFamily: 'Tajawal',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.edit_location_alt_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
