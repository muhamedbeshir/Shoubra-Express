import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/custom_button.dart';

/// Onboarding screen with PageView of 3 introduction pages.
///
/// Pages:
/// 1. Shopping — "تسوق منتجات البقالة"
/// 2. Delivery — "توصيل سريع"
/// 3. Payment — "ادفع بأمان"
///
/// Includes dot indicators, skip button, and next/get started button.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onSkip() {
    _completeOnboarding();
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() {
    // TODO: Save onboarding completion flag to SharedPreferences
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with skip button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              child: Row(
                children: [
                  // Skip button
                  TextButton(
                    onPressed: _onSkip,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'تخط',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Dot indicators
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      _pages.length,
                      (index) => _buildDot(index),
                    ),
                  ),
                  const Spacer(),
                  // Empty space for symmetry
                  const SizedBox(width: 64),
                ],
              ),
            ),
            // PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(
                    icon: _pages[index].icon,
                    iconBackground: _pages[index].iconBackground,
                    iconColor: _pages[index].iconColor,
                    title: _pages[index].title,
                    description: _pages[index].description,
                  );
                },
              ),
            ),
            // Bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: CustomButton(
                text: isLastPage ? 'ابدأ الآن' : 'التالي',
                onPressed: _onNext,
                type: ButtonType.primary,
                size: ButtonSize.large,
                isFullWidth: true,
                icon: isLastPage
                    ? null
                    : const Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                iconPosition: IconPosition.start,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    final isActive = index == _currentPage;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  static final List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      icon: Icons.shopping_bag_rounded,
      iconBackground: Color(0xFFCCFBF1),
      iconColor: AppColors.primary,
      title: 'تسوق منتجات البقالة',
      description:
          'اختر من آلاف المنتجات الطازجة بأفضل الأسعار وجودة عالية',
    ),
    _OnboardingPageData(
      icon: Icons.location_on_rounded,
      iconBackground: Color(0xFFD1FAE5),
      iconColor: AppColors.secondary,
      title: 'توصيل سريع',
      description:
          'نوصل طلبك لباب البيت في أقل من ٣٠ دقيقة — أسرع من أي وقت مضى',
    ),
    _OnboardingPageData(
      icon: Icons.credit_card_rounded,
      iconBackground: Color(0xFFFEF3C7),
      iconColor: AppColors.warning,
      title: 'ادفع بأمان',
      description:
          'خيارات دفع متعددة وآمنة — كاش، كارد، أو محفظة إلكترونية',
    ),
  ];
}

/// Data model for an onboarding page.
class _OnboardingPageData {
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String description;

  const _OnboardingPageData({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.description,
  });
}

/// A single onboarding page widget.
class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBackground,
              boxShadow: [
                BoxShadow(
                  color: iconColor.withValues(alpha: 0.15),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 64,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 48),
          // Title
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Description
          Text(
            description,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
