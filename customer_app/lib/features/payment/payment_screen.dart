import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// ────────────────────────────────────────────────────────────────
// Design System Tokens
// ────────────────────────────────────────────────────────────────
const Color _primary = Color(0xFF0F766E);
const Color _secondary = Color(0xFF10B981);
const Color _accent = Color(0xFFF97316);
const Color _background = Color(0xFFF8FAFC);
const Color _surface = Color(0xFFFFFFFF);
const Color _textPrimary = Color(0xFF111827);
const Color _textMuted = Color(0xFF6B7280);
const Color _borderColor = Color(0xFFE5E7EB);

// ────────────────────────────────────────────────────────────────
// Models
// ────────────────────────────────────────────────────────────────
class _PaymentMethod {
  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final bool enabled;

  const _PaymentMethod({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    this.enabled = true,
  });
}

const _paymentMethods = [
  _PaymentMethod(
    id: 'card',
    name: 'بطاقة ائتمان',
    subtitle: 'فيزا / ماستركارد',
    icon: Icons.credit_card_outlined,
  ),
  _PaymentMethod(
    id: 'wallet',
    name: 'المحفظة',
    subtitle: 'الرصيد المتوفر: 250 ج.م',
    icon: Icons.account_balance_wallet_outlined,
  ),
  _PaymentMethod(
    id: 'cod',
    name: 'الدفع عند الاستلام',
    subtitle: 'نقداً عند التوصيل',
    icon: Icons.lock_outline,
  ),
  _PaymentMethod(
    id: 'bank',
    name: 'تحويل بنكي',
    subtitle: 'InstaPay',
    icon: Icons.account_balance_outlined,
  ),
];

// ────────────────────────────────────────────────────────────────
// Providers
// ────────────────────────────────────────────────────────────────
final selectedPaymentProvider = StateProvider<String>((_) => 'cod');

// ────────────────────────────────────────────────────────────────
// Payment Screen
// ────────────────────────────────────────────────────────────────
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _isProcessing = false;

  Future<void> _confirmPayment() async {
    setState(() => _isProcessing = true);
    // Simulate payment processing
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _isProcessing = false);
    context.push('/order-confirmation');
  }

  void _showSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedMethod = ref.watch(selectedPaymentProvider);
    const total = 63.50; // Example total from cart

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(),
      body: _isProcessing
          ? _buildProcessingOverlay()
          : _buildBody(selectedMethod),
      bottomNavigationBar: _buildBottomBar(total, selectedMethod),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _surface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_forward_ios, color: _textPrimary, size: 20),
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'طريقة الدفع',
        style: TextStyle(
          color: _textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Container(color: _borderColor, height: 0.5),
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              color: _primary,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'جاري معالجة الدفع...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'يرجى الانتظار قليلاً',
            style: TextStyle(fontSize: 14, color: _textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(String selectedMethod) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Padding(
            padding: const EdgeInsets.only(bottom: 12, right: 4),
            child: Text(
              'اختر طريقة الدفع',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
          ),

          // Payment method cards
          ..._paymentMethods.map((method) => _PaymentMethodCard(
            method: method,
            isSelected: method.id == selectedMethod,
            onTap: () => ref.read(selectedPaymentProvider.notifier).state = method.id,
          )),

          const SizedBox(height: 20),

          // Summary Card
          _buildSummaryCard(),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    const total = 63.50;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ملخص الطلب',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'إجمالي الطلب',
                  style: TextStyle(fontSize: 14, color: _textMuted),
                ),
                Text(
                  '$total ج.م',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(double total, String selectedMethod) {
    final method = _paymentMethods.firstWhere((m) => m.id == selectedMethod);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: _surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Payment method indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(method.icon, size: 16, color: _primary),
                      const SizedBox(width: 6),
                      Text(
                        method.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'إجمالي الطلب: ',
                        style: TextStyle(fontSize: 13, color: _textMuted),
                      ),
                      Text(
                        '$total ج.م',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _confirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: _surface,
                    disabledBackgroundColor: _primary.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: _surface,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'تأكيد الدفع',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Payment Method Card
// ────────────────────────────────────────────────────────────────
class _PaymentMethodCard extends StatelessWidget {
  final _PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: method.enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? _primary.withValues(alpha: 0.04) : _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? _primary : _borderColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [
                // Radio button
                Radio<String>(
                  value: method.id,
                  groupValue: isSelected ? method.id : null,
                  onChanged: method.enabled ? (_) => onTap() : null,
                  activeColor: _primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 4),

                // Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isSelected ? _primary.withValues(alpha: 0.1) : _borderColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    method.icon,
                    color: isSelected ? _primary : _textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? _primary : _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        method.subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                // Success check
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: _primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: _surface, size: 14),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
