import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class NotificationItem {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String timestamp;

  NotificationItem({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.timestamp,
  });
}

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      icon: Icons.shopping_cart_outlined,
      iconColor: AppColors.success,
      iconBgColor: AppColors.successContainer,
      title: 'تم توصيل طلبك #28580',
      timestamp: 'منذ ساعتين',
    ),
    NotificationItem(
      icon: Icons.local_offer_outlined,
      iconColor: AppColors.accent,
      iconBgColor: AppColors.accentContainer,
      title: 'خصم 20% على الفواكه',
      timestamp: 'منذ ٥ ساعات',
    ),
    NotificationItem(
      icon: Icons.account_balance_wallet_outlined,
      iconColor: AppColors.primary,
      iconBgColor: AppColors.primaryContainer,
      title: 'تم إضافة 100 ج.م إلى محفظتك',
      timestamp: 'أمس',
    ),
    NotificationItem(
      icon: Icons.local_shipping_outlined,
      iconColor: AppColors.info,
      iconBgColor: AppColors.infoContainer,
      title: 'طلبك #28594 قيد التوصيل',
      timestamp: 'أمس',
    ),
    NotificationItem(
      icon: Icons.check_circle_outline,
      iconColor: AppColors.secondary,
      iconBgColor: AppColors.secondaryContainer,
      title: 'توصيل مجاني اليوم',
      timestamp: '٢ يونيو',
    ),
  ];

  bool _showDeleteAll = false;

  @override
  void initState() {
    super.initState();
    _notifications.isNotEmpty ? _showDeleteAll = true : _showDeleteAll = false;
  }

  void _deleteAll() {
    setState(() {
      _notifications.clear();
      _showDeleteAll = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = _notifications.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        title: Text(
          'الإشعارات',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_showDeleteAll)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 22),
              onPressed: _deleteAll,
              tooltip: 'حذف الكل',
            ),
        ],
      ),
      body: isEmpty ? _buildEmptyState(context) : _buildNotificationsList(context),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(48),
              ),
              child: const Icon(
                Icons.notifications_none,
                size: 48,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'لا توجد إشعارات',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'سوف تظهر الإشعارات الجديدة هنا',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsList(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 80, color: AppColors.outlineVariant),
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return _buildNotificationTile(context, notification);
        },
      ),
    );
  }

  Widget _buildNotificationTile(BuildContext context, NotificationItem notification) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon circle
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: notification.iconBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              notification.icon,
              color: notification.iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  notification.timestamp,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
