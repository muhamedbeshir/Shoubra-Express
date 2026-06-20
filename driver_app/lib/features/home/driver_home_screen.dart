import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/order_card.dart';
import '../../core/widgets/loading_shimmer.dart';
import '../../providers/driver_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/location_provider.dart';

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(driverProvider.notifier).loadDriverProfile();
      ref.read(driverProvider.notifier).loadTodayEarnings();
      ref.read(orderProvider.notifier).loadIncomingOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final driverState = ref.watch(driverProvider);
    final orderState = ref.watch(orderProvider);
    final locationState = ref.watch(locationProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(driverState),
            
            // Online Toggle
            _buildOnlineToggle(driverState, locationState),
            
            // Stats
            _buildStats(driverState),
            
            const Divider(height: 1),
            
            // Section header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'الطلبات الواردة',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (orderState.incomingOrders.isNotEmpty)
                    GestureDetector(
                      onTap: () => context.push('/incoming-orders'),
                      child: const Text(
                        'عرض الكل',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Incoming orders
            Expanded(
              child: orderState.isLoading
                  ? const ShimmerList(itemCount: 3)
                  : orderState.incomingOrders.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: orderState.incomingOrders.length.clamp(0, 3),
                          itemBuilder: (context, index) {
                            final order = orderState.incomingOrders[index];
                            return OrderCard(
                              storeName: order.storeName,
                              itemsSummary:
                                  '${order.items.length} items • ${order.items.take(3).map((e) => e.name).join('، ')}',
                              amount: order.total,
                              distance: order.distanceKm ?? 0,
                              isNew: true,
                              isPulsing: true,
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

            // Bottom navigation
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(DriverState driverState) {
    final driver = driverState.driver;
    final initials = driver != null && driver.name.isNotEmpty
        ? driver.name.substring(0, 1).toUpperCase()
        : 'D';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: AppColors.primary,
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver?.name ?? 'محمد علي',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: driverState.isOnline
                            ? AppColors.success
                            : AppColors.textMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      driverState.isOnline ? 'متصل' : 'غير متصل',
                      style: TextStyle(
                        color: driverState.isOnline
                            ? AppColors.success
                            : Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Notifications
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () => context.push('/notification-settings'),
          ),
          // Profile
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildOnlineToggle(DriverState driverState, LocationState locationState) {
    final isOnline = driverState.isOnline;

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          GestureDetector(
            onTap: driverState.isToggling
                ? null
                : () async {
                    await ref.read(driverProvider.notifier).toggleOnline();
                    if (mounted) {
                      final updatedState = ref.read(driverProvider);
                      if (updatedState.isOnline) {
                        await ref.read(locationProvider.notifier).startTracking();
                      } else {
                        ref.read(locationProvider.notifier).stopTracking();
                      }
                    }
                  },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: isOnline ? AppColors.success : AppColors.textMuted,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (isOnline ? AppColors.success : AppColors.textMuted)
                        .withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isOnline ? Icons.wifi : Icons.wifi_off,
                      key: ValueKey(isOnline),
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isOnline ? 'متصل الآن' : 'غير متصل',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Tajawal',
                      color: Colors.white,
                    ),
                  ),
                  if (driverState.isToggling)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isOnline
                ? 'أنت متصل الآن — تستقبل طلبات التوصيل'
                : 'عند إيقاف الاستقبال، لن تستقبل طلبات جديدة',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(DriverState driverState) {
    final earnings = driverState.todayEarnings;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              value: driverState.driver != null
                  ? '${AppFormatters.formatRating(driverState.driver!.rating)} ★'
                  : '4.8 ★',
              label: 'التقييم',
              valueColor: AppColors.accent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatCard(
              value: driverState.driver != null
                  ? '${driverState.driver!.totalDeliveries}'
                  : '125',
              label: 'طلبات مكتملة',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatCard(
              value: earnings != null
                  ? earnings.hours.toStringAsFixed(0)
                  : '٢٤',
              label: 'ساعة التشغيل',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 16),
          Text(
            'لا توجد طلبات جديدة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'عند وصول طلب جديد، سيظهر هنا',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_outlined, 'الرئيسية', true, null),
          _navItem(Icons.receipt_long_outlined, 'الطلبات', false, () => context.push('/incoming-orders')),
          _navItem(Icons.account_balance_wallet_outlined, 'الأرباح', false, () => context.push('/earnings')),
          _navItem(Icons.person_outline, 'الملف', false, () => context.push('/profile')),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primary : AppColors.textMuted,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? AppColors.primary : AppColors.textMuted,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
