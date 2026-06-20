import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/constants/api_constants.dart';
import '../../data/models/coupon_model.dart';
import '../../data/repositories/api_providers.dart';

// ────────────────────────────────────────────────────────────────
// Coupons Provider
// ────────────────────────────────────────────────────────────────
final couponsProvider = FutureProvider<List<CouponModel>>((ref) async {
  final apiClient = ref.read(apiClientProvider);
  try {
    final response = await apiClient.get(ApiConstants.myCoupons);
    final List<dynamic> jsonList;
    if (response is List) {
      jsonList = response;
    } else if (response is Map<String, dynamic> && response['data'] is List) {
      jsonList = response['data'] as List<dynamic>;
    } else {
      jsonList = [];
    }
    return jsonList
        .map((e) => CouponModel.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    throw Exception('Failed to load coupons: $e');
  }
});

// ────────────────────────────────────────────────────────────────
// Coupons Screen
// ────────────────────────────────────────────────────────────────
class CouponsScreen extends ConsumerStatefulWidget {
  const CouponsScreen({super.key});

  @override
  ConsumerState<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends ConsumerState<CouponsScreen> {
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
    final couponsAsync = ref.watch(couponsProvider);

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
            couponsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              error: (error, _) => _buildError(context, error),
              data: (coupons) {
                final activeCoupons = coupons.where((c) => c.isValid && !c.isUsed).toList();
                final expiredCoupons = coupons.where((c) => !c.isValid || c.isUsed).toList();

                return ListView(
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
                    if (activeCoupons.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'لا توجد كوبونات نشطة',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textMuted,
                              ),
                        ),
                      )
                    else
                      ...activeCoupons.map((coupon) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildCouponCard(context, coupon, true),
                          )),

                    // Expired Coupons
                    if (expiredCoupons.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'الكوبونات المنتهية',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      ...expiredCoupons.map((coupon) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildCouponCard(context, coupon, false),
                          )),
                    ],
                  ],
                );
              },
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

  Widget _buildError(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ في تحميل الكوبونات',
              style: TextStyle(fontSize: 16, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(couponsProvider),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCard(BuildContext context, CouponModel coupon, bool isActive) {
    final discountText = coupon.discountType == 'percentage'
        ? 'خصم ${coupon.discountValue.toStringAsFixed(0)}%'
        : 'خصم ${coupon.discountValue.toStringAsFixed(0)} ج.م';

    final subtitle = coupon.description ?? discountText;
    final expiryText = coupon.validUntil != null
        ? 'صالح حتى ${coupon.validUntil!.day} ${_monthName(coupon.validUntil!.month)}'
        : '';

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
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isActive ? AppColors.textSecondary : AppColors.textMuted,
                        ),
                  ),
                  if (expiryText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      expiryText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isActive ? AppColors.textMuted : AppColors.textMuted,
                          ),
                    ),
                  ],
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

  String _monthName(int month) {
    const months = [
      '', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return months[month];
  }
}
