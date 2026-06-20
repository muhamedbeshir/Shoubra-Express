import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/address_model.dart';
import '../../data/models/cart_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/address_provider.dart';
import '../../providers/order_provider.dart';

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
// Checkout Screen
// ────────────────────────────────────────────────────────────────
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(addressProvider.notifier).getAddresses();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _showSnackbar(String message, {Color bg = _primary}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
        backgroundColor: bg,
      ),
    );
  }

  Future<void> _confirmOrder() async {
    final addressState = ref.read(addressProvider);
    final selectedAddress = addressState.selectedAddress;

    if (selectedAddress == null) {
      _showSnackbar('يرجى اختيار عنوان التوصيل', bg: const Color(0xFFEF4444));
      return;
    }

    setState(() => _isSubmitting = true);

    final order = await ref.read(orderProvider.notifier).createOrder(
      addressId: selectedAddress.id,
      paymentMethod: 'cod',
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (order != null) {
      // Clear cart after successful order
      ref.read(cartProvider.notifier).clearCart();
      context.push('/payment');
    } else {
      final error = ref.read(orderProvider).error;
      _showSnackbar(error ?? 'حدث خطأ أثناء تأكيد الطلب', bg: const Color(0xFFEF4444));
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressProvider);
    final cartState = ref.watch(cartProvider);
    final deliveryNote = _noteController.text;
    final items = cartState.items;
    final subtotal = cartState.subtotal;
    final deliveryFee = cartState.deliveryFee;
    final discount = cartState.discount;
    final total = cartState.total;

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(),
      body: _isSubmitting
          ? _buildLoadingOverlay()
          : _buildBody(addressState, items, subtotal, deliveryFee, discount, total, deliveryNote),
      bottomNavigationBar: _buildBottomBar(total),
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
        'إتمام الطلب',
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

  Widget _buildLoadingOverlay() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: _primary, strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            'جاري تأكيد الطلب...',
            style: TextStyle(
              fontSize: 15,
              color: _textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    AddressState addressState,
    List<CartItemModel> items,
    double subtotal,
    double deliveryFee,
    double discount,
    double total,
    String deliveryNote,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address Section
          _buildAddressSection(addressState),
          const SizedBox(height: 16),

          // Cart Items Summary
          _buildItemsSection(items),
          const SizedBox(height: 16),

          // Order Summary
          _buildSummarySection(subtotal, deliveryFee, discount, total),
          const SizedBox(height: 16),

          // Delivery Note
          _buildDeliveryNoteSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAddressSection(AddressState addressState) {
    final addresses = addressState.addresses;
    final selectedAddress = addressState.selectedAddress;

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
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 20, color: _primary),
                const SizedBox(width: 8),
                const Text(
                  'عنوان التوصيل',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showAddressPicker(addresses, selectedAddress),
                  child: const Text(
                    'تغيير العنوان',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (addressState.isLoading && addresses.isEmpty)
              const Center(child: CircularProgressIndicator(color: _primary))
            else if (addresses.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'لا توجد عناوين. يرجى إضافة عنوان أولاً.',
                    style: TextStyle(fontSize: 13, color: _textMuted),
                  ),
                ),
              )
            else
              // Address cards
              ...addresses.map((address) {
                final isSelected = selectedAddress?.id == address.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => ref.read(addressProvider.notifier).selectAddress(address),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? _primary.withValues(alpha: 0.04) : _background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? _primary : _borderColor,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Radio<int>(
                            value: address.id,
                            // ignore: deprecated_member_use
                            groupValue: selectedAddress?.id,
                            activeColor: _primary,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            // ignore: deprecated_member_use
                            onChanged: (_) => ref.read(addressProvider.notifier).selectAddress(address),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected ? _primary.withValues(alpha: 0.1) : _borderColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              address.label.contains('منزل') || address.label.contains('home')
                                  ? Icons.home_outlined
                                  : Icons.business_outlined,
                              color: isSelected ? _primary : _textMuted,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      address.label,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? _primary : _textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (address.isDefault)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: _primary.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'افتراضي',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: _primary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  address.fullAddress,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _textMuted,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _showAddressPicker(List<AddressModel> addresses, AddressModel? selectedAddress) {
    if (addresses.isEmpty) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: _primary, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'اختر عنوان التوصيل',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => context.pop(),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: _borderColor),
              const SizedBox(height: 8),
              ...addresses.map((a) {
                final isSel = selectedAddress?.id == a.id;
                return ListTile(
                  leading: Icon(
                    a.label.contains('منزل') || a.label.contains('home')
                        ? Icons.home_outlined
                        : Icons.business_outlined,
                    color: isSel ? _primary : _textMuted,
                  ),
                  title: Text(a.label, style: TextStyle(fontWeight: isSel ? FontWeight.w600 : FontWeight.normal)),
                  subtitle: Text(a.fullAddress, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: isSel ? const Icon(Icons.check_circle, color: _primary) : null,
                  onTap: () {
                    ref.read(addressProvider.notifier).selectAddress(a);
                    Navigator.of(ctx).pop();
                  },
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push('/add-address');
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إضافة عنوان جديد'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primary,
                    side: const BorderSide(color: _primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemsSection(List<CartItemModel> items) {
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
            Row(
              children: [
                const Icon(Icons.shopping_bag_outlined, size: 18, color: _textPrimary),
                const SizedBox(width: 8),
                const Text(
                  'منتجات الطلب',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.length} أصناف',
                  style: const TextStyle(fontSize: 13, color: _textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  // Thumbnail
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: _primary.withValues(alpha: 0.08),
                    ),
                    child: Icon(Icons.shopping_bag_outlined, size: 22, color: _primary.withValues(alpha: 0.5)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productName,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _textPrimary),
                        ),
                        Text(
                          '${item.unit} × ${item.quantity}',
                          style: const TextStyle(fontSize: 12, color: _textMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(item.price * item.quantity).toStringAsFixed(2)} ج.م',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _primary),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection(double subtotal, double deliveryFee, double discount, double total) {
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
          children: [
            _summaryRow('سعر المنتجات', '$subtotal ج.م'),
            const SizedBox(height: 10),
            _summaryRow('التوصيل', deliveryFee == 0 ? 'مجاني' : '$deliveryFee ج.م',
              valueColor: deliveryFee == 0 ? _secondary : null,
            ),
            const SizedBox(height: 10),
            _summaryRow('الخصم', '${discount.toStringAsFixed(2)} ج.م',
              valueColor: _secondary,
            ),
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
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor, TextStyle? labelStyle, TextStyle? valueStyle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle ?? const TextStyle(fontSize: 14, color: _textMuted)),
        Text(
          value,
          style: valueStyle ?? TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: valueColor ?? _textPrimary),
        ),
      ],
    );
  }

  Widget _buildDeliveryNoteSection() {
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
            Row(
              children: [
                const Icon(Icons.notes_outlined, size: 18, color: _accent),
                const SizedBox(width: 8),
                const Text(
                  'ملاحظات للتوصل',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 3,
              maxLength: 200,
              decoration: InputDecoration(
                hintText: 'أضف ملاحظاتك هنا...',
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
                contentPadding: const EdgeInsets.all(16),
                counterStyle: const TextStyle(fontSize: 11, color: _textMuted),
                counterText: '',
              ),
            ),
            if (_noteController.text.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${_noteController.text.length}/200',
                  style: const TextStyle(fontSize: 11, color: _textMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(double total) {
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
                    onPressed: _isSubmitting ? null : _confirmOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: _surface,
                      disabledBackgroundColor: _primary.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _isSubmitting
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
                                'تأكيد الطلب',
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
