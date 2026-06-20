import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';

// ────────────────────────────────────────────────────────────────
// Design System Tokens
// ────────────────────────────────────────────────────────────────
const Color _primary = Color(0xFF0F766E);
const Color _background = Color(0xFFF8FAFC);
const Color _surface = Color(0xFFFFFFFF);
const Color _textPrimary = Color(0xFF111827);
const Color _textMuted = Color(0xFF6B7280);
const Color _borderColor = Color(0xFFE5E7EB);
const Color _deliveringColor = Color(0xFF0F766E);
const Color _deliveredColor = Color(0xFF10B981);
const Color _cancelledColor = Color(0xFFEF4444);

// ────────────────────────────────────────────────────────────────
// Helpers
// ────────────────────────────────────────────────────────────────
String _statusLabel(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return 'قيد الانتظار';
    case OrderStatus.confirmed:
      return 'تم التأكيد';
    case OrderStatus.preparing:
      return 'جاري التحضير';
    case OrderStatus.outForDelivery:
      return 'جاري التوصيل';
    case OrderStatus.delivered:
      return 'تم التوصيل';
    case OrderStatus.cancelled:
      return 'ملغية';
    case OrderStatus.refunded:
      return 'مسترجع';
  }
}

Color _statusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return const Color(0xFFF59E0B);
    case OrderStatus.confirmed:
    case OrderStatus.preparing:
    case OrderStatus.outForDelivery:
      return _deliveringColor;
    case OrderStatus.delivered:
      return _deliveredColor;
    case OrderStatus.cancelled:
    case OrderStatus.refunded:
      return _cancelledColor;
  }
}

Color _statusBgColor(OrderStatus status) {
  return _statusColor(status).withValues(alpha: 0.1);
}

bool _isActiveStatus(OrderStatus status) {
  return status == OrderStatus.confirmed ||
      status == OrderStatus.preparing ||
      status == OrderStatus.outForDelivery;
}

String _formatDate(DateTime date) {
  final months = [
    '', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];
  return '${date.day} ${months[date.month]} ${date.year}';
}

// ────────────────────────────────────────────────────────────────
// Providers
// ────────────────────────────────────────────────────────────────
final filterIndexProvider = StateProvider<int>((_) => 0);

// ────────────────────────────────────────────────────────────────
// Order History Screen
// ────────────────────────────────────────────────────────────────
class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  static const _filters = ['الكل', 'جارية', 'تم التوصيل', 'ملغية'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(orderProvider.notifier).getOrders();
    });
  }

  List<OrderModel> _getFilteredOrders(List<OrderModel> orders, int filterIndex) {
    switch (filterIndex) {
      case 0:
        return List.from(orders);
      case 1:
        return orders.where((o) => _isActiveStatus(o.status)).toList();
      case 2:
        return orders.where((o) => o.status == OrderStatus.delivered).toList();
      case 3:
        return orders.where((o) => o.status == OrderStatus.cancelled).toList();
      default:
        return List.from(orders);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final filterIndex = ref.watch(filterIndexProvider);
    final filteredOrders = _getFilteredOrders(orderState.orders, filterIndex);

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterTabs(),
          const SizedBox(height: 4),
          Expanded(
            child: orderState.isLoading && orderState.orders.isEmpty
                ? const Center(child: CircularProgressIndicator(color: _primary))
                : orderState.error != null && orderState.orders.isEmpty
                    ? _buildErrorState(orderState.error!)
                    : filteredOrders.isEmpty
                        ? _buildEmptyState(_filters[filterIndex])
                        : _buildOrdersList(filteredOrders),
          ),
        ],
      ),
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
        'طلباتي',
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

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: _cancelledColor),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ في تحميل الطلبات',
              style: TextStyle(fontSize: 16, color: _textPrimary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(fontSize: 13, color: _textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => ref.read(orderProvider.notifier).getOrders(refresh: true),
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

  Widget _buildFilterTabs() {
    final filterIndex = ref.watch(filterIndexProvider);

    return Container(
      color: _surface,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: List.generate(_filters.length, (index) {
            final isSelected = index == filterIndex;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => ref.read(filterIndexProvider.notifier).state = index,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? _primary : _background,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected ? _primary : _borderColor,
                    ),
                  ),
                  child: Text(
                    _filters[index],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? _surface : _textMuted,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String filterLabel) {
    String icon;
    String message;
    String suggestion;

    switch (filterLabel) {
      case 'جارية':
        icon = '🚚';
        message = 'لا توجد طلبات جارية';
        suggestion = 'جميع طلباتك قيد التوصيل ستظهر هنا';
        break;
      case 'تم التوصيل':
        icon = '📦';
        message = 'لا توجد طلبات مُسلمة';
        suggestion = 'الطلبات التي تم توصيلها ستظهر هنا';
        break;
      case 'ملغية':
        icon = '❌';
        message = 'لا توجد طلبات ملغية';
        suggestion = 'الطلبات الملغية ستظهر هنا';
        break;
      default:
        icon = '🛍️';
        message = 'لا توجد طلبات';
        suggestion = 'عندما تقوم بطلب منتجات، ستظهر طلباتك هنا';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              suggestion,
              style: const TextStyle(fontSize: 14, color: _textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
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
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<OrderModel> orders) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _OrderCard(
          order: order,
            onTap: () => context.push('/order-details/${order.id}'),
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Order Card
// ────────────────────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  String _itemsPreview() {
    return order.items.map((item) => item.product.name).take(3).join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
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
                // Header row: order ID + status pill
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'طلب #${order.orderNumber.isNotEmpty ? order.orderNumber : order.id.toString()}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _statusBgColor(order.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _statusLabel(order.status),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _statusColor(order.status),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Store name
                if (order.storeName != null)
                  Row(
                    children: [
                      const Icon(Icons.store_outlined, size: 14, color: _textMuted),
                      const SizedBox(width: 6),
                      Text(
                        order.storeName!,
                        style: const TextStyle(fontSize: 13, color: _textMuted),
                      ),
                    ],
                  ),
                if (order.storeName != null)
                  const SizedBox(height: 10),

                // Items preview
                Text(
                  _itemsPreview(),
                  style: const TextStyle(
                    fontSize: 13,
                    color: _textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),

                // Footer row: total + date
                Row(
                  children: [
                    Text(
                      '${order.total.toStringAsFixed(2)} ج.م',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _primary,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 12, color: _textMuted),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(order.createdAt),
                          style: const TextStyle(fontSize: 12, color: _textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_back_ios,
                      size: 14,
                      color: _textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
