import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  bool _showTerms = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الشروط والأحكام'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showTerms = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _showTerms ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: _showTerms
                            ? [BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                              )]
                            : null,
                      ),
                      child: const Text(
                        'الشروط والأحكام',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showTerms = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !_showTerms ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: !_showTerms
                            ? [BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                              )]
                            : null,
                      ),
                      child: const Text(
                        'سياسة الخصوصية',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _showTerms ? _buildTerms() : _buildPrivacy(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerms() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection('الشروط والأحكام',
            'باستخدامك لتطبيق شبرا إكسبرس، فإنك توافق على الالتزام بهذه الشروط والأحكام. '
            'إذا كنت لا توافق على أي من هذه الشروط، يرجى عدم استخدام التطبيق. '
            'تحتفظ الشركة بالحق في تحديث هذه الشروط في أي وقت دون إشعار مسبق.'),
        _buildSection('تسجيل الحساب',
            'للاستفادة من خدمات شبرا إكسبرس، يجب عليك إنشاء حساب بإدخال بيانات صحيحة وكاملة. '
            'أنت المسؤول الوحيد عن الحفاظ على سرية معلومات حسابك وكلمة المرور. '
            'يجب إخطارنا فوراً بأي استخدام غير مصرح به لحسابك.'),
        _buildSection('تقديم الطلبات',
            'عند تقديم طلب عبر التطبيق، فإنك تقدم عرضاً لشراء المنتجات المحددة. '
            'نحتفظ بالحق في رفض أو إلغاء أي طلب لأي سبب، بما في ذلك توفر المنتج، '
            'أخطاء في التسعير، أو مشاكل في عنوان التوصيل. يتم تأكيد الطلب فقط بعد إرسال إشعار التأكيد.'),
        _buildSection('الدفع',
            'تتوفر طرق دفع متعددة تشمل الدفع نقداً عند الاستلام، والبطاقات الائتمانية، '
            'والمحافظ الإلكترونية. جميع المدفوعات تتم بالجنيه المصري (ج.م).'),
        _buildSection('التوصيل',
            'نحن نسعى لتوصيل طلباتك في أسرع وقت ممكن، بمتوسط وقت توصيل يتراوح بين 25-35 دقيقة. '
            'وقت التوصيل تقديري وقد يختلف حسب الظروف المرورية والموقع.'),
        _buildSection('الإرجاع والاسترداد',
            'إذا لم تكن راضياً عن المنتجات المستلمة، يرجى التواصل مع الدعم الفني خلال 24 ساعة من الاستلام.'),
      ],
    );
  }

  Widget _buildPrivacy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSection('سياسة الخصوصية',
            'نحن في شبرا إكسبرس نلتزم بحماية خصوصيتك وبياناتك الشخصية. '
            'توضح سياسة الخصوصية هذه كيفية جمع واستخدام وحماية المعلومات التي تقدمها عند استخدام تطبيقنا.'),
        _buildSection('المعلومات التي نجمعها',
            'قد نقوم بجمع المعلومات التالية: الاسم الكامل، رقم الهاتف، عنوان البريد الإلكتروني، '
            'عنوان التوصيل، بيانات الموقع، سجل الطلبات، معلومات الدفع، وتفضيلات التسوق.'),
        _buildSection('كيف نستخدم معلوماتك',
            'نستخدم معلوماتك لتجهيز وتوصيل طلباتك، تحسين خدماتنا، التواصل معك بخصوص طلباتك، '
            'إرسال عروض ترويجية (بموافقتك)، وتحليل أنماط الاستخدام لتطوير التطبيق.'),
        _buildSection('مشاركة المعلومات',
            'نحن لا نبيع أو نؤجر معلوماتك الشخصية لأطراف ثالثة. قد نشارك معلوماتك مع شركائنا '
            'في التوصيل والمتاجر لتجهيز طلباتك فقط.'),
        _buildSection('حماية البيانات',
            'نطبق إجراءات أمنية مناسبة لحماية معلوماتك من الوصول غير المصرح به أو التعديل أو الإفشاء.'),
        _buildSection('حقوقك',
            'لديك الحق في الوصول إلى بياناتك الشخصية وتصحيحها أو حذفها في أي وقت.'),
      ],
    );
  }

  Widget _buildSection(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontFamily: 'Noto Sans Arabic',
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}
