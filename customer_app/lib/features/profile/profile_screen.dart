import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class ProfileMenuItem {
  final IconData icon;
  final String title;
  final Color? iconColor;
  final Color? iconBgColor;
  final String? routeName;
  final bool isDestructive;
  final VoidCallback? onTap;

  ProfileMenuItem({
    required this.icon,
    required this.title,
    this.iconColor,
    this.iconBgColor,
    this.routeName,
    this.isDestructive = false,
    this.onTap,
  });
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static final List<ProfileMenuItem> _menuItems = [
    ProfileMenuItem(
      icon: Icons.person_outline,
      title: 'ملفي الشخصي',
      iconColor: AppColors.primary,
      iconBgColor: AppColors.primaryContainer,
    ),
    ProfileMenuItem(
      icon: Icons.location_on_outlined,
      title: 'عناويني',
      iconColor: AppColors.accent,
      iconBgColor: AppColors.accentContainer,
      routeName: 'addresses',
    ),
    ProfileMenuItem(
      icon: Icons.check_circle_outline,
      title: 'طلباتي',
      iconColor: AppColors.success,
      iconBgColor: AppColors.successContainer,
    ),
    ProfileMenuItem(
      icon: Icons.favorite_outline,
      title: 'المفضلة',
      iconColor: AppColors.error,
      iconBgColor: AppColors.errorContainer,
    ),
    ProfileMenuItem(
      icon: Icons.star_outline,
      title: 'نقاط الولاء',
      iconColor: AppColors.warning,
      iconBgColor: AppColors.warningContainer,
    ),
    ProfileMenuItem(
      icon: Icons.account_balance_wallet_outlined,
      title: 'المحفظة',
      iconColor: AppColors.primary,
      iconBgColor: AppColors.primaryContainer,
    ),
    ProfileMenuItem(
      icon: Icons.grid_view_outlined,
      title: 'الكوبونات',
      iconColor: AppColors.secondary,
      iconBgColor: AppColors.secondaryContainer,
    ),
    ProfileMenuItem(
      icon: Icons.card_giftcard,
      title: 'دعوة الأصدقاء',
      iconColor: AppColors.tertiary,
      iconBgColor: AppColors.tertiaryContainer,
    ),
    ProfileMenuItem(
      icon: Icons.notifications_outlined,
      title: 'الإشعارات',
      iconColor: AppColors.info,
      iconBgColor: AppColors.infoContainer,
    ),
    ProfileMenuItem(
      icon: Icons.settings_outlined,
      title: 'الإعدادات',
      iconColor: AppColors.textMuted,
      iconBgColor: AppColors.surfaceVariant,
    ),
    ProfileMenuItem(
      icon: Icons.help_outline,
      title: 'مركز المساعدة',
      iconColor: AppColors.info,
      iconBgColor: AppColors.infoContainer,
    ),
    ProfileMenuItem(
      icon: Icons.chat_bubble_outline,
      title: 'الدعم الفني',
      iconColor: AppColors.primary,
      iconBgColor: AppColors.primaryContainer,
    ),
    ProfileMenuItem(
      icon: Icons.logout,
      title: 'تسجيل الخروج',
      iconColor: AppColors.error,
      iconBgColor: AppColors.errorContainer,
      isDestructive: true,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        title: Text(
          'حسابي',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 24),
            _buildMenuSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
              borderRadius: BorderRadius.circular(34),
            ),
            child: Center(
              child: Text(
                'مأ',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Name & Phone
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'محمد أحمد',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '+20 100 XXX XXXX',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Column(
      children: List.generate(_menuItems.length, (index) {
        final item = _menuItems[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index < _menuItems.length - 1 ? 6 : 0),
          child: _buildMenuItem(context, item),
        );
      }),
    );
  }

  Widget _buildMenuItem(BuildContext context, ProfileMenuItem item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            if (item.isDestructive) {
              _showLogoutDialog(context);
            } else if (item.routeName != null) {
              context.push('/${item.routeName}');
            } else if (item.onTap != null) {
              item.onTap!();
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.iconBgColor ?? AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.icon,
                    color: item.iconColor ?? AppColors.textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                // Title
                Expanded(
                  child: Text(
                    item.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: item.isDestructive ? AppColors.error : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                // Arrow
                Icon(
                  Icons.arrow_back_ios,
                  color: AppColors.textMuted,
                  size: 16,
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('تسجيل الخروج'),
          content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                // Handle logout
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}
