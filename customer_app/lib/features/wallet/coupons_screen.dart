import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class CouponData {
  final String code;
  final String description;
  final String expiry;
  final bool isActive;

  CouponData({
    required this.code,
    required this.description,
    required this.expiry,
    this.isActive = true,
  });
}

class CouponsScreen extends ConsumerStatefulWidget {
  const CouponsScreen({super.key});

  @override
  ConsumerState<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends ConsumerState<CouponsScreen> {
  final List<CouponData> _activeCoupons = [
    CouponData(
      code: 'SAVE20',
      description: 'خصم 20% على أول طلب',
      expiry: 'صالح حتى 30 يونيو',
    ),
    CouponData(
      code: 'FREE10',
      description: 'توصيل مجاني للطلبات فوق 100 ج.م',
      expiry: 'صالح حتى 15 يوليو',
    ),
    CouponData(
      code: 'WELCOME',
      description: '50 ج.م خصم للمستخدمين الجدد',
      expiry: 'صالح حتى 31 ديسمبر',
    ),
  ];

  final List<CouponData> _expiredCoupons = [
    CouponData(
      code: 'OLD5',
      description: '5% خصم على جميع المنتجات',
      expiry: 'انتهي في ١ يونيو',
      isActive: false,
    ),
  ];

  String? _copiedCode;

  void _copyCode(String code) {
    setState(() {
      _copiedCode = code;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedCode = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        title: Text(
          'الكوبونات',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              children: [
                // Active Coupons
                Text(
                  'الكوبونات النشطة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                ..._activeCoupons.map((coupon) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildCouponCard(context, coupon),
                    )),

                // Expired Coupons
                if (_expiredCoupons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'الكوبونات المنتهية',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ..._expiredCoupons.map((coupon) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildCouponCard(context, coupon),
                      )),
                ],
              ],
            ),
            // Copy toast
            if (_copiedCode != null)
              Positioned(
                bottom: 24,
                left: 16,
                right: 16,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.textPrimary,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Text(
                      'تم نسخ الكود $_copiedCode',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCard(BuildContext context, CouponData coupon) {
    final isActive = coupon.isActive;

    return Container(
      decoration: BoxDecoration(
        color: isActive ? AppColors.surface : AppColors.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.outlineVariant : AppColors.outline.withValues(alpha: 0.4),
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Coupon icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primaryContainer
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isActive ? Icons.local_offer : Icons.local_offer_outlined,
                color: isActive ? AppColors.primary : AppColors.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.code,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: isActive ? AppColors.textPrimary : AppColors.textMuted,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    coupon.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isActive ? AppColors.textSecondary : AppColors.textMuted,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    coupon.expiry,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isActive ? AppColors.textMuted : AppColors.textMuted,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Action button
            if (isActive)
              SizedBox(
                height: 36,
                child: ElevatedButton(
                  onPressed: () => _copyCode(coupon.code),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'نسخ',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'منتهي',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
