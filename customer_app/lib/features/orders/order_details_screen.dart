import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(orderProvider.notifier).getOrder(int.parse(widget.orderId));
    });
  }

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
        return AppColors.warning;
      case OrderStatus.confirmed:
      case OrderStatus.preparing:
      case OrderStatus.outForDelivery:
        return AppColors.primary;
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
      case OrderStatus.refunded:
        return AppColors.error;
    }
  }

  List<Map<String, dynamic>> _buildTimelineSteps(OrderModel order) {
    final steps = <Map<String, dynamic>>[];
    steps.add({
      'status': 'تم تأكيد الطلب',
      'time': Formatters.formatTime(order.createdAt),
      'completed': order.status.index >= OrderStatus.confirmed.index,
    });
    steps.add({
      'status': 'جاري تجهيز الطلب',
      'time': '',
      'completed': order.status.index >= OrderStatus.preparing.index,
    });
    steps.add({
      'status': 'جاري التوصيل',
      'time': '',
      'completed': order.status.index >= OrderStatus.outForDelivery.index,
    });
    steps.add({
      'status': 'تم التوصيل',
      'time': order.deliveredAt != null ? Formatters.formatTime(order.deliveredAt!) : '',
      'completed': order.status == OrderStatus.delivered,
    });
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);

    if (orderState.isLoading && orderState.selectedOrder == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('طلب #${Formatters.toArabicNumbers(widget.orderId)}'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final order = orderState.selectedOrder;
    if (order == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('طلب #${Formatters.toArabicNumbers(widget.orderId)}'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                orderState.error ?? 'لم يتم العثور على الطلب',
                style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(orderProvider.notifier).getOrder(int.parse(widget.orderId));
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('إعادة المحاولة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final steps = _buildTimelineSteps(order);

    return Scaffold(
      appBar: AppBar(
        title: Text('طلباتي'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'طلب #${Formatters.toArabicNumbers(order.orderNumber.isNotEmpty ? order.orderNumber : order.id.toString())}',
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _statusColor(order.status),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      _statusLabel(order.status),
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Timeline
            _buildTimeline(steps),
            const Divider(height: 1),
            // Items
            _buildItemsSection(order),
            const Divider(height: 1),
            // Payment info
            _buildInfoSection(order),
            const SizedBox(height: 16),
            // Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  CustomButton(
                    text: 'تتبع الطلب',
                    onPressed: () => context.push('/order-tracking/${order.id}'),
                  ),
                  const SizedBox(height: 8),
                  CustomButton(
                    text: 'إعادة الطلب',
                    onPressed: () {},
                    isOutline: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(List<Map<String, dynamic>> steps) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'حالة الطلب',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.map((step) {
            final completed = step['completed'] as bool;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: completed ? AppColors.primary : AppColors.border,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      step['status'] as String,
                      style: TextStyle(
                        fontFamily: 'Noto Sans Arabic',
                        fontSize: 14,
                        color: completed ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (step['time'] != null && (step['time'] as String).isNotEmpty)
                    Text(
                      step['time'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildItemsSection(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'منتجات الطلب',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.shopping_bag, color: AppColors.textMuted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product.name,
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${item.product.unit} × ${item.quantity}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${item.totalPrice.toStringAsFixed(2)} ج.م',
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildInfoSection(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          _buildInfoRow('الدفع', order.paymentMethod ?? 'غير محدد'),
          const Divider(height: 1),
          _buildInfoRow(
            'التوصيل إلى',
            order.deliveryAddress?.fullAddress ?? 'غير محدد',
          ),
          const Divider(height: 1),
          _buildInfoRow(
            'وقت الطلب',
            Formatters.formatTime(order.createdAt),
          ),
          const Divider(height: 1),
          _buildInfoRow('المجموع', '${order.total.toStringAsFixed(2)} ج.م'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Noto Sans Arabic',
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Noto Sans Arabic',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
