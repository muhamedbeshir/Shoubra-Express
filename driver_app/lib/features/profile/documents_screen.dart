import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/driver_app_bar.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const DriverAppBar(title: 'المستندات'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _docItem(
              Icons.description_outlined,
              'رخصة قيادة',
              DocumentStatus.verified,
            ),
            const SizedBox(height: 8),
            _docItem(
              Icons.assignment_outlined,
              'رخصة المركبة',
              DocumentStatus.verified,
            ),
            const SizedBox(height: 8),
            _docItem(
              Icons.badge_outlined,
              'بطاقة الرقم القومي',
              DocumentStatus.pending,
            ),
            const SizedBox(height: 8),
            _docItem(
              Icons.health_and_safety_outlined,
              'شهادة صحية',
              DocumentStatus.verified,
            ),
            const SizedBox(height: 8),
            _docItem(
              Icons.person_outline,
              'صورة شخصية',
              DocumentStatus.verified,
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_outlined, size: 18),
                label: const Text('رفع مستند جديد'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _docItem(IconData icon, String name, DocumentStatus status) {
    final (Color statusColor, String statusText, IconData statusIcon) = switch (status) {
      DocumentStatus.verified => (AppColors.success, 'موثقة ✅', Icons.check_circle),
      DocumentStatus.pending => (AppColors.warning, 'في انتظار المراجعة ⏳', Icons.access_time),
      DocumentStatus.rejected => (AppColors.error, 'مرفوض ❌', Icons.cancel),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            statusIcon,
            color: statusColor,
            size: 22,
          ),
        ],
      ),
    );
  }
}

enum DocumentStatus { verified, pending, rejected }
