import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/driver_app_bar.dart';
import '../../providers/driver_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driverState = ref.watch(driverProvider);
    final driver = driverState.driver;
    final initials = driver != null && driver.name.isNotEmpty
        ? driver.name.substring(0, 1).toUpperCase()
        : 'MA';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const DriverAppBar(title: 'الملف الشخصي'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Profile header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    driver?.name ?? 'محمد علي',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    driver?.phone ?? '+20 100 XXX XXXX',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: driverState.isOnline
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.textMuted.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      driverState.isOnline ? 'متصل' : 'غير متصل',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: driverState.isOnline
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Details
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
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
                  _detailRow('الاسم', driver?.name ?? 'محمد علي أحمد'),
                  _divider(),
                  _detailRow('البريد الإلكتروني', driver?.email ?? 'mohamed@example.com'),
                  _divider(),
                  _detailRow('رقم الهاتف', driver?.phone ?? '+20 100 XXX XXXX'),
                  _divider(),
                  _detailRow('تاريخ الميلاد', '١٥ مارس ١٩٩٠'),
                  _divider(),
                  _detailRow('الجنسية', 'مصري'),
                  _divider(),
                  _detailRow(
                    'المركبة',
                    driver?.vehicleModel ?? 'تويوتا يارس ٢٠٢٣ (أبيض)',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Edit button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('تعديل البيانات'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Menu items
            _menuItem(
              Icons.description_outlined,
              'المستندات',
              () => context.push('/documents'),
            ),
            _menuItem(
              Icons.settings_outlined,
              'الإعدادات',
              () => context.push('/settings'),
            ),
            _menuItem(
              Icons.help_outline,
              'مركز المساعدة',
              () {},
            ),
            _menuItem(
              Icons.bar_chart_outlined,
              'أدائي',
              () => context.push('/performance'),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, indent: 16, endIndent: 16);
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap) {
    return Container(
      color: Colors.white,
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_left,
          size: 20,
          color: AppColors.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }
}
