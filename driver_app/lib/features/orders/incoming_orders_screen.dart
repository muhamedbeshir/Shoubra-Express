import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/driver_app_bar.dart';
import '../../core/widgets/order_card.dart';
import '../../core/widgets/loading_shimmer.dart';
import '../../providers/order_provider.dart';

class IncomingOrdersScreen extends ConsumerStatefulWidget {
  const IncomingOrdersScreen({super.key});

  @override
  ConsumerState<IncomingOrdersScreen> createState() => _IncomingOrdersScreenState();
}

class _IncomingOrdersScreenState extends ConsumerState<IncomingOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).loadIncomingOrders();
      ref.read(orderProvider.notifier).startPolling();
    });
  }

  @override
  void dispose() {
    ref.read(orderProvider.notifier).stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const DriverAppBar(title: 'الطلبات الواردة'),
      body: Column(
        children: [
          // Online status indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'متصل — تستقبل طلبات',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
                const Spacer(),
                Text(
                  '${orderState.incomingOrders.length} طلب',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Order list
          Expanded(
            child: orderState.isLoading && orderState.incomingOrders.isEmpty
                ? const ShimmerList()
                : orderState.incomingOrders.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () => ref.read(orderProvider.notifier).loadIncomingOrders(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: orderState.incomingOrders.length,
                          itemBuilder: (context, index) {
                            final order = orderState.incomingOrders[index];
                            return OrderCard(
                              storeName: order.storeName,
                              itemsSummary:
                                  '${order.items.length} items • ${order.items.take(3).map((e) => e.name).join('، ')}',
                              amount: order.total,
                              distance: order.distanceKm ?? 0,
                              isNew: true,
                              isPulsing: index == 0,
                              onAccept: () {
                                ref.read(orderProvider.notifier).acceptOrder(order.id);
                                context.push('/order-details?id=${order.id}');
                              },
                              onDecline: () {
                                ref.read(orderProvider.notifier).declineOrder(order.id);
                              },
                              onTap: () => context.push('/order-details?id=${order.id}'),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(36),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 36,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد طلبات جديدة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'عند وصول طلب جديد، سيظهر هنا',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              ref.read(orderProvider.notifier).loadIncomingOrders();
            },
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('تحديث'),
          ),
        ],
      ),
    );
  }
}
