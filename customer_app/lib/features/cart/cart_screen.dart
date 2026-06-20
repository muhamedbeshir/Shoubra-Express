import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/cart_item_model.dart';
import '../../providers/cart_provider.dart';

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
const Color _error = Color(0xFFEF4444);
const Color _borderColor = Color(0xFFE5E7EB);

// ────────────────────────────────────────────────────────────────
// Cart Screen
// ────────────────────────────────────────────────────────────────
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final TextEditingController _promoController = TextEditingController();
  bool _isApplyingPromo = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(cartProvider.notifier).getCart();
    });
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim();
    if (code.isEmpty) {
      _showSnackbar('يرجى إدخال كود الخصم');
      return;
    }
    setState(() => _isApplyingPromo = true);
    ref.read(cartProvider.notifier).applyCoupon(code).then((_) {
      if (!mounted) return;
      setState(() => _isApplyingPromo = false);
      final state = ref.read(cartProvider);
      if (state.error != null) {
        _showSnackbar(state.error!);
      } else {
        _showSnackbar('تم تطبيق الخصم بنجاح!');
      }
    });
  }

  void _removeCoupon() {
    ref.read(cartProvider.notifier).removeCoupon();
    _promoController.clear();
    _showSnackbar('تم إلغاء الخصم');
  }

  void _showSnackbar(String message) {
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
    final cartState = ref.watch(cartProvider);
    final items = cartState.items;
    final promoDiscount = cartState.discount;
    final promoApplied = cartState.appliedCoupon != null;

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(cartState.itemCount),
      body: cartState.isLoading && items.isEmpty
          ? const Center(child: CircularProgressIndicator(color: _primary))
          : cartState.error != null && items.isEmpty
              ? _buildErrorState(cartState.error!)
              : items.isEmpty
                  ? _buildEmptyState()
                  : _buildCartContent(items, promoDiscount, promoApplied),
      bottomNavigationBar: items.isNotEmpty ? _buildBottomBar(cartState) : null,
    );
  }

  PreferredSizeWidget _buildAppBar(int itemCount) {
    return AppBar(
      backgroundColor: _surface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_forward_ios, color: _textPrimary, size: 20),
        onPressed: () => context.pop(),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'سلة التسوق',
            style: const TextStyle(
              color: _textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$itemCount عناصر',
              style: const TextStyle(
                color: _primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Container(color: _borderColor, height: 0.5),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shopping_cart_outlined, size: 48, color: _primary),
            ),
            const SizedBox(height: 24),
            const Text(
              'سلة التسوق فارغة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'لم تقم بإضافة أي منتجات بعد',
              style: TextStyle(
                fontSize: 14,
                color: _textMuted,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => context.go('/'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: _surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'تسوق الآن',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: _error),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ في تحميل السلة',
              style: TextStyle(fontSize: 16, color: _textPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: const TextStyle(fontSize: 13, color: _textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => ref.read(cartProvider.notifier).getCart(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: _surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartContent(List<CartItemModel> items, double promoDiscount, bool promoApplied) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              // Swipe hint
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.swipe, size: 14, color: _textMuted.withValues(alpha: 0.6)),
                    const SizedBox(width: 6),
                    Text(
                      'اسحب للحذف',
                      style: TextStyle(
                        fontSize: 12,
                        color: _textMuted.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),

              // Cart items
              ...items.map((item) => _CartItemCard(
                key: ValueKey(item.id),
                item: item,
                onIncrement: () {
                  ref.read(cartProvider.notifier).updateQuantity(
                    cartItemId: item.id,
                    quantity: item.quantity + 1,
                  );
                },
                onDecrement: () {
                  if (item.quantity > 1) {
                    ref.read(cartProvider.notifier).updateQuantity(
                      cartItemId: item.id,
                      quantity: item.quantity - 1,
                    );
                  }
                },
                onDismissed: () {
                  ref.read(cartProvider.notifier).removeItem(item.id);
                  _showSnackbar('تم حذف ${item.productName} من السلة');
                },
              )),

              const SizedBox(height: 16),

              // Promo code
              _buildPromoSection(promoDiscount, promoApplied),

              const SizedBox(height: 16),

              // Summary
              _buildSummary(promoDiscount, promoApplied),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPromoSection(double promoDiscount, bool promoApplied) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.discount_outlined, size: 18, color: _accent),
              const SizedBox(width: 8),
              Text(
                'كود الخصم',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              if (promoApplied) ...[
                const Spacer(),
                GestureDetector(
                  onTap: _removeCoupon,
                  child: Text(
                    'إلغاء',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _error,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoController,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: promoApplied ? 'تم تطبيق الخصم' : 'أدخل كود الخصم',
                      hintTextDirection: TextDirection.rtl,
                      filled: true,
                      fillColor: _background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _primary, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: promoApplied
                          ? const Icon(Icons.check_circle, color: _secondary, size: 20)
                          : null,
                    ),
                    enabled: !promoApplied,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: promoApplied ? null : _applyPromo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: _surface,
                      disabledBackgroundColor: _primary.withValues(alpha: 0.5),
                      disabledForegroundColor: _surface.withValues(alpha: 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    child: _isApplyingPromo
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _surface,
                            ),
                          )
                        : const Text(
                            'تطبيق',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(double promoDiscount, bool promoApplied) {
    final cartState = ref.watch(cartProvider);
    final subtotal = cartState.subtotal;
    final delivery = cartState.deliveryFee;
    final total = cartState.total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          _summaryRow('المجموع الفرعي', '$subtotal ج.م'),
          const SizedBox(height: 10),
          _summaryRow('رسوم التوصيل', delivery == 0 ? 'مجاني' : '$delivery ج.م',
            valueColor: delivery == 0 ? _secondary : null,
          ),
          if (promoApplied) ...[
            const SizedBox(height: 10),
            _summaryRow('الخصم', '-$promoDiscount ج.م',
              valueColor: _secondary,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: _borderColor, height: 1, thickness: 1),
          ),
          _summaryRow('الإجمالي', '$total ج.م',
            labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _textPrimary),
            valueStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _primary),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor, TextStyle? labelStyle, TextStyle? valueStyle}) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: labelStyle ?? const TextStyle(fontSize: 14, color: _textMuted)),
          Text(
            value,
            style: valueStyle ?? TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: valueColor ?? _textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(CartState cartState) {
    final total = cartState.total;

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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الإجمالي',
                      style: TextStyle(fontSize: 12, color: _textMuted),
                    ),
                    Text(
                      '$total ج.م',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: cartState.isLoading ? null : () => context.push('/checkout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: _surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: cartState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _surface,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'متابعة إلى الدفع',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 20),
                            ],
                          ),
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
// Cart Item Card
// ────────────────────────────────────────────────────────────────
class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onDismissed;

  const _CartItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: _error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text(
              'حذف',
              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDismissed(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Thumbnail
                _ProductThumbnail(name: item.productName),
                const SizedBox(width: 12),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.unit,
                        style: const TextStyle(
                          fontSize: 13,
                          color: _textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Quantity selector
                          _QuantitySelector(
                            quantity: item.quantity,
                            onIncrement: onIncrement,
                            onDecrement: onDecrement,
                          ),
                          // Price
                          Text(
                            '${item.price.toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Product Thumbnail
// ────────────────────────────────────────────────────────────────
class _ProductThumbnail extends StatelessWidget {
  final String name;

  const _ProductThumbnail({required this.name});

  IconData _productIcon() {
    if (name.contains('طماطم')) return Icons.circle;
    if (name.contains('خيار')) return Icons.eco;
    if (name.contains('بصل')) return Icons.circle_outlined;
    if (name.contains('ليمون')) return Icons.radio_button_checked;
    return Icons.shopping_bag_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            _primary.withValues(alpha: 0.12),
            _primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        _productIcon(),
        color: _primary.withValues(alpha: 0.5),
        size: 32,
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Quantity Selector
// ────────────────────────────────────────────────────────────────
class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _QuantitySelector({
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityButton(
            icon: Icons.add,
            onTap: onIncrement,
          ),
          Container(
            width: 36,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
          _QuantityButton(
            icon: Icons.remove,
            onTap: quantity > 1 ? onDecrement : null,
            disabled: quantity <= 1,
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool disabled;

  const _QuantityButton({
    required this.icon,
    this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: disabled ? Colors.transparent : _primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: disabled ? _textMuted.withValues(alpha: 0.4) : _primary,
        ),
      ),
    );
  }
}
