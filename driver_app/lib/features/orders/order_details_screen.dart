import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/driver_app_bar.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/loading_shimmer.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = int.tryParse(widget.orderId);
      if (id != null) {
        ref.read(orderProvider.notifier).loadOrderDetails(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final order = orderState.currentOrder;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: DriverAppBar(
        title: 'تفاصيل الطلب #${widget.orderId}',
      ),
      body: orderState.isLoading && order == null
          ? const ShimmerList()
          : order == null
              ? const Center(child: Text('الطلب غير موجود'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            StatusBadge(
                              text: order.statusLabel,
                              type: _getStatusBadgeType(order.status),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              AppFormatters.relativeTime(order.createdAt),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Customer card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _buildCustomerCard(order),
                      ),

                      // Order items
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Text(
                          'المنتجات',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                      ...order.items.map((item) => _buildOrderItem(item)),

                      // Total
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _buildTotalCard(order),
                      ),

                      // Action buttons
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: _buildActionButtons(order),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildCustomerCard(dynamic order) {
    return Container(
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
          Text(
            order.customerName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  order.customerAddress,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.customerPhone,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.phone_outlined, size: 16),
                  label: const Text('اتصال'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.chat_outlined, size: 16),
                  label: const Text('واتساب'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsapp,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(dynamic item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'الكمية: ${item.quantity}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            AppFormatters.formatCurrency(item.totalPrice),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(dynamic order) {
    return Container(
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
          _totalRow('مجموع المنتجات', AppFormatters.formatCurrency(order.subtotal)),
          const SizedBox(height: 8),
          _totalRow('رسوم التوصيل', AppFormatters.formatCurrency(order.deliveryFee)),
          const Divider(height: 20),
          _totalRow(
            'الإجمالي',
            AppFormatters.formatCurrency(order.total),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool isTotal = false}) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(dynamic order) {
    final List<Widget> buttons = [];

    if (order.status == 'assigned' || order.status == 'driver_assigned') {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              final id = int.tryParse(widget.orderId);
              if (id != null) {
                ref.read(orderProvider.notifier).pickupOrder(id);
              }
            },
            icon: const Icon(Icons.shopping_bag_outlined, size: 20),
            label: const Text('استلام الطلب'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      );
    }

    if (order.status == 'picked_up') {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              final id = int.tryParse(widget.orderId);
              if (id != null) {
                ref.read(orderProvider.notifier).startDelivery(id);
                context.push('/navigation');
              }
            },
            icon: const Icon(Icons.navigation_outlined, size: 20),
            label: const Text('بدء التوصيل'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      );
    }

    if (order.status == 'in_transit') {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              final id = int.tryParse(widget.orderId);
              if (id != null) {
                ref.read(orderProvider.notifier).confirmDelivery(id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تأكيد التوصيل بنجاح')),
                );
              }
            },
            icon: const Icon(Icons.check_circle_outline, size: 20),
            label: const Text('تأكيد التوصيل'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      );
    }

    if (buttons.isEmpty) {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/navigation'),
            icon: const Icon(Icons.navigation_outlined, size: 20),
            label: const Text('بدء التوصيل'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      );
    }

    return Column(
      children: buttons,
    );
  }

  StatusBadgeType _getStatusBadgeType(String status) {
    switch (status) {
      case 'pending':
        return StatusBadgeType.pending;
      case 'confirmed':
      case 'preparing':
        return StatusBadgeType.info;
      case 'ready':
      case 'assigned':
      case 'driver_assigned':
        return StatusBadgeType.active;
      case 'picked_up':
      case 'in_transit':
        return StatusBadgeType.warning;
      case 'delivered':
        return StatusBadgeType.success;
      case 'cancelled':
        return StatusBadgeType.error;
      default:
        return StatusBadgeType.default_;
    }
  }
}
