import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _orderNotifications = true;
  bool _offerNotifications = false;
  bool _arabicLanguage = true;
  bool _soundEnabled = true;
  bool _darkMode = false;
  bool _saveData = false;

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('حذف الحساب'),
          content: const Text('هل أنت متأكد من حذف حسابك؟ لا يمكن التراجع عن هذا الإجراء.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                // Handle account deletion
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        title: Text(
          'الإعدادات',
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
            _buildSettingsGroup(
              context,
              title: 'عام',
              items: [
                _buildToggleItem(
                  context,
                  label: 'إشعارات الطلبات',
                  icon: Icons.shopping_bag_outlined,
                  value: _orderNotifications,
                  onChanged: (v) => setState(() => _orderNotifications = v),
                ),
                _buildToggleItem(
                  context,
                  label: 'إشعارات العروض',
                  icon: Icons.local_offer_outlined,
                  value: _offerNotifications,
                  onChanged: (v) => setState(() => _offerNotifications = v),
                ),
                _buildToggleItem(
                  context,
                  label: 'اللغة',
                  icon: Icons.language_outlined,
                  subtitle: _arabicLanguage ? 'العربية' : 'English',
                  trailing: _buildLanguageToggle(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSettingsGroup(
              context,
              title: 'التطبيق',
              items: [
                _buildToggleItem(
                  context,
                  label: 'إشعار الصوت',
                  icon: Icons.volume_up_outlined,
                  value: _soundEnabled,
                  onChanged: (v) => setState(() => _soundEnabled = v),
                ),
                _buildToggleItem(
                  context,
                  label: 'الوضع الليلي',
                  icon: Icons.dark_mode_outlined,
                  value: _darkMode,
                  onChanged: (v) => setState(() => _darkMode = v),
                ),
                _buildToggleItem(
                  context,
                  label: 'حفظ البيانات',
                  icon: Icons.save_outlined,
                  value: _saveData,
                  onChanged: (v) => setState(() => _saveData = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSettingsGroup(
              context,
              title: 'حسابي',
              items: [
                _buildArrowItem(
                  context,
                  label: 'تغيير كلمة المرور',
                  icon: Icons.lock_outline,
                  onTap: () {},
                ),
                _buildArrowItem(
                  context,
                  label: 'حذف الحساب',
                  icon: Icons.delete_forever_outlined,
                  iconColor: AppColors.error,
                  textColor: AppColors.error,
                  onTap: _showDeleteAccountDialog,
                ),
              ],
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'الإصدار 1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(
    BuildContext context, {
    required String title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < items.length - 1 ? 0 : 0,
                ),
                child: Column(
                  children: [
                    items[index],
                    if (index < items.length - 1)
                      const Divider(height: 1, indent: 56, color: AppColors.outlineVariant),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleItem(
    BuildContext context, {
    required String label,
    required IconData icon,
    String? subtitle,
    bool? value,
    ValueChanged<bool>? onChanged,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.textMuted, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
              ],
            ),
          ),
          if (trailing != null)
            trailing
          else if (value != null && onChanged != null)
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withValues(alpha: 0.5),
            ),
        ],
      ),
    );
  }

  Widget _buildLanguageToggle(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _arabicLanguage = !_arabicLanguage;
        });
      },
      child: Container(
        width: 72,
        height: 34,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: _arabicLanguage ? AppColors.primary : AppColors.surfaceVariant,
          border: Border.all(
            color: _arabicLanguage ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              left: _arabicLanguage ? 38 : 2,
              top: 2,
              bottom: 2,
              child: Container(
                width: 30,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    _arabicLanguage ? 'ع' : 'EN',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArrowItem(
    BuildContext context, {
    required String label,
    required IconData icon,
    Color? iconColor,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.textMuted).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor ?? AppColors.textMuted, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: textColor ?? AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Icon(
              Icons.arrow_back_ios,
              color: textColor ?? AppColors.textMuted,
              size: 16,
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ),
    );
  }
}
