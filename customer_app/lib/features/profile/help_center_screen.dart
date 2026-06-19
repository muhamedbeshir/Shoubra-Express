import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class HelpCategory {
  final IconData icon;
  final String title;
  final Color color;

  HelpCategory({
    required this.icon,
    required this.title,
    required this.color,
  });
}

class FaqItem {
  final String question;
  final String answer;

  FaqItem({
    required this.question,
    required this.answer,
  });
}

class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _expandedFaqIndex;

  final List<HelpCategory> _categories = [
    HelpCategory(icon: Icons.local_shipping_outlined, title: 'الطلبات والتوصيل', color: AppColors.primary),
    HelpCategory(icon: Icons.credit_card_outlined, title: 'الدفع والفواتير', color: AppColors.accent),
    HelpCategory(icon: Icons.person_outline, title: 'الحساب والتسجيل', color: AppColors.secondary),
    HelpCategory(icon: Icons.local_offer_outlined, title: 'الكوبونات والخصومات', color: AppColors.warning),
    HelpCategory(icon: Icons.directions_bike_outlined, title: 'التوصيل والاستلام', color: AppColors.info),
    HelpCategory(icon: Icons.replay_outlined, title: 'الإرجاع والاسترداد', color: AppColors.error),
  ];

  final List<FaqItem> _faqItems = [
    FaqItem(
      question: 'كيف يمكنني تتبع طلبي؟',
      answer: 'يمكنك تتبع طلبك من خلال الذهاب إلى "طلباتي" في القائمة الرئيسية، ثم اختيار الطلب الذي تريد تتبعه. ستظهر لك حالة الطلب بالتفصيل مع تحديثات مباشرة عن موقعه.',
    ),
    FaqItem(
      question: 'ما هي طرق الدفع المتاحة؟',
      answer: 'نوفر عدة طرق للدفع منها: الدفع نقداً عند الاستلام، الدفع عبر المحفظة الإلكترونية، بطاقات الائتمان (فيزا/ماستركارد)، والتحويل البنكي.',
    ),
    FaqItem(
      question: 'كم تستغرق عملية التوصيل؟',
      answer: 'تستغرق عملية التوصيل عادة من ٣٠ إلى ٦٠ دقيقة حسب موقعك وازدحام الطرق. يمكنك تتبع طلبك مباشرة لمعرفة الوقت المتبقي.',
    ),
    FaqItem(
      question: 'كيف يمكنني إلغاء الطلب؟',
      answer: 'يمكنك إلغاء الطلب قبل تجهيزه من خلال الذهاب إلى "طلباتي" واختيار إلغاء الطلب. في حالة تم تجهيز الطلب بالفعل، يرجى التواصل مع الدعم الفني.',
    ),
    FaqItem(
      question: 'هل يمكنني تغيير عنوان التوصيل؟',
      answer: 'نعم، يمكنك تغيير عنوان التوصيل قبل تجهيز الطلب من خلال تعديل العنوان في تفاصيل الطلب. بعد التجهيز، يرجى التواصل مع الدعم الفني لتعديل العنوان.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          'مركز المساعدة',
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Search bar
            TextField(
              controller: _searchController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث في المساعدة',
                hintTextDirection: TextDirection.rtl,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textHint,
                    ),
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 22),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: AppColors.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 24),

            // Help categories grid
            _buildCategoriesGrid(context),
            const SizedBox(height: 28),

            // FAQ section
            Text(
              'الأسئلة الشائعة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            _buildFaqSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        return _buildCategoryCard(context, category);
      },
    );
  }

  Widget _buildCategoryCard(BuildContext context, HelpCategory category) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(category.icon, color: category.color, size: 22),
                ),
                const SizedBox(height: 8),
                Text(
                  category.title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaqSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: List.generate(_faqItems.length, (index) {
          final isExpanded = _expandedFaqIndex == index;
          final faq = _faqItems[index];
          return Column(
            children: [
              if (index > 0)
                const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.outlineVariant),
              InkWell(
                onTap: () {
                  setState(() {
                    _expandedFaqIndex = isExpanded ? null : index;
                  });
                },
                borderRadius: BorderRadius.vertical(
                  top: index == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: index == _faqItems.length - 1 ? const Radius.circular(16) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              faq.question,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          Icon(
                            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: AppColors.textMuted,
                            size: 22,
                          ),
                        ],
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            faq.answer,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.6,
                                ),
                          ),
                        ),
                        crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 300),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
