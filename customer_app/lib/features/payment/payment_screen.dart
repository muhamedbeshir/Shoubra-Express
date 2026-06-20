import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/payment_method_model.dart';
import '../../providers/payment_provider.dart';
import '../../providers/cart_provider.dart';

// ────────────────────────────────────────────────────────────────
// Design System Tokens
// ────────────────────────────────────────────────────────────────
const Color _primary = Color(0xFF0F766E);
const Color _background = Color(0xFFF8FAFC);
const Color _surface = Color(0xFFFFFFFF);
const Color _textPrimary = Color(0xFF111827);
const Color _textMuted = Color(0xFF6B7280);
const Color _borderColor = Color(0xFFE5E7EB);

// ────────────────────────────────────────────────────────────────
// Selected payment method provider
// ────────────────────────────────────────────────────────────────
final selectedPaymentTypeProvider = StateProvider<String>((_) => 'cash');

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

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(paymentProvider.notifier).getPaymentMethods();
    });
  }

  IconData _methodIcon(String type) {
    switch (type) {
      case 'card':
        return Icons.credit_card_outlined;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'cash':
        return Icons.lock_outline;
      default:
        return Icons.account_balance_outlined;
    }
  }

  String _methodSubtitle(PaymentMethodModel method) {
    if (method.lastFour != null) {
      return '**** ${method.lastFour}';
    }
    if (method.type == 'wallet') {
      final wallet = ref.read(paymentProvider).wallet;
      return 'الرصيد المتوفر: $wallet ج.م';
    }
    if (method.type == 'cash') {
      return 'نقداً عند التوصيل';
    }
    return method.details ?? '';
  }

  Future<void> _confirmPayment() async {
    setState(() => _isProcessing = true);
    // Simulate payment processing
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _isProcessing = false);
    context.push('/order-confirmation');
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(paymentProvider);
    final cartState = ref.watch(cartProvider);
    final selectedType = ref.watch(selectedPaymentTypeProvider);
    final total = cartState.total;

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(),
      body: _isProcessing
          ? _buildProcessingOverlay()
          : _buildBody(paymentState, selectedType),
      bottomNavigationBar: _buildBottomBar(total, selectedType, paymentState),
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

  Widget _buildBody(PaymentState paymentState, String selectedType) {
    final methods = paymentState.paymentMethods;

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
          if (paymentState.isLoading && methods.isEmpty)
            const Center(child: CircularProgressIndicator(color: _primary))
          else if (methods.isEmpty)
            _buildDefaultMethods(selectedType)
          else
            ...methods.map((method) {
              final isSelected = method.type == selectedType;
              return _PaymentMethodCard(
                type: method.type,
                selectedType: selectedType,
                label: method.label,
                subtitle: _methodSubtitle(method),
                icon: _methodIcon(method.type),
                isSelected: isSelected,
                onTap: () => ref.read(selectedPaymentTypeProvider.notifier).state = method.type,
              );
            }),

          const SizedBox(height: 20),

          // Summary Card
          _buildSummaryCard(),
        ],
      ),
    );
  }

  Widget _buildDefaultMethods(String selectedType) {
    // Fallback default methods when API hasn't loaded
    const defaults = [
      {'type': 'card', 'name': 'بطاقة ائتمان', 'subtitle': 'فيزا / ماستركارد', 'icon': Icons.credit_card_outlined},
      {'type': 'wallet', 'name': 'المحفظة', 'subtitle': 'الرصيد المتوفر', 'icon': Icons.account_balance_wallet_outlined},
      {'type': 'cash', 'name': 'الدفع عند الاستلام', 'subtitle': 'نقداً عند التوصيل', 'icon': Icons.lock_outline},
    ];
    return Column(
      children: defaults.map((m) {
        final isSelected = m['type'] == selectedType;
        return _PaymentMethodCard(
          type: m['type'] as String,
          selectedType: selectedType,
          label: m['name'] as String,
          subtitle: m['type'] == 'wallet'
              ? 'الرصيد المتوفر: ${ref.read(paymentProvider).wallet} ج.م'
              : m['subtitle'] as String,
          icon: m['icon'] as IconData,
          isSelected: isSelected,
          onTap: () => ref.read(selectedPaymentTypeProvider.notifier).state = m['type'] as String,
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard() {
    final total = ref.watch(cartProvider).total;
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

  Widget _buildBottomBar(double total, String selectedType, PaymentState paymentState) {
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
                      Icon(_methodIcon(selectedType), size: 16, color: _primary),
                      const SizedBox(width: 6),
                      Text(
                        selectedType == 'card' ? 'بطاقة ائتمان' :
                        selectedType == 'wallet' ? 'المحفظة' :
                        selectedType == 'cash' ? 'الدفع عند الاستلام' : 'تحويل بنكي',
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
  final String type;
  final String selectedType;
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.type,
    required this.selectedType,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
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
                  value: type,
                  // ignore: deprecated_member_use
                  groupValue: selectedType,
                  activeColor: _primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  // ignore: deprecated_member_use
                  onChanged: (_) => onTap(),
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
                    icon,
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
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? _primary : _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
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
