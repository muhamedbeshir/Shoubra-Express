import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/driver_app_bar.dart';
import '../../core/widgets/stat_card.dart';

class PerformanceScreen extends StatelessWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const DriverAppBar(title: 'أدائي'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Stats grid
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '4.8 ★',
                      label: 'التقييم',
                      valueColor: AppColors.accent,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      value: '125',
                      label: 'طلبات مكتملة',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      value: '92%',
                      label: 'نسبة القبول',
                      valueColor: AppColors.success,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: StatCard(
                      value: '٤٥ث',
                      label: 'وقت الاستجابة',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Performance chart
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'آخر 7 أيام',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildBar('السبت', 60),
                          _buildBar('الأحد', 45),
                          _buildBar('الإثنين', 80),
                          _buildBar('الثلاثاء', 55),
                          _buildBar('الأربعاء', 90, isHighlighted: true),
                          _buildBar('الخميس', 70),
                          _buildBar('الجمعة', 75),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Rating breakdown
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'توزيع التقييمات',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _ratingBar('5 نجوم', 80),
                    const SizedBox(height: 8),
                    _ratingBar('4 نجوم', 12),
                    const SizedBox(height: 8),
                    _ratingBar('3 نجوم', 5),
                    const SizedBox(height: 8),
                    _ratingBar('2 نجوم', 2),
                    const SizedBox(height: 8),
                    _ratingBar('1 نجمة', 1),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Recent reviews
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'آخر التقييمات',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _reviewItem('أحمد علي', 5, 'توصيل سريع وممتاز'),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _reviewItem('محمد', 4, 'جيد'),
            const Divider(height: 1, indent: 16, endIndent: 16),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(String day, double heightPercent, {bool isHighlighted = false}) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: double.infinity,
            height: heightPercent * 1.2,
            decoration: BoxDecoration(
              color: isHighlighted ? AppColors.accent : AppColors.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            day,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _ratingBar(String label, int percentage) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage / 100,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '$percentage%',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewItem(String name, int rating, String comment) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    size: 16,
                    color: AppColors.star,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            comment,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
