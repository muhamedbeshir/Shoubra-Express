import 'package:flutter/material.dart';
import '../../core/constants/color_constants.dart';
import '../../core/widgets/driver_app_bar.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _newOrders = true;
  bool _paymentAlerts = true;
  bool _systemMessages = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const DriverAppBar(title: 'الإشعارات'),
      body: Column(
        children: [
          const SizedBox(height: 8),

          // Notifications section
          _sectionHeader('الإشعارات'),
          _buildToggle('إشعارات الطلبات الجديدة', _newOrders, (v) {
            setState(() => _newOrders = v);
          }),
          _buildToggle('إشعارات الدفع', _paymentAlerts, (v) {
            setState(() => _paymentAlerts = v);
          }),
          _buildToggle('رسائل النظام', _systemMessages, (v) {
            setState(() => _systemMessages = v);
          }),

          _sectionHeader('الصوت والاهتزاز'),
          _buildToggle('إشعارات الصوت', _soundEnabled, (v) {
            setState(() => _soundEnabled = v);
          }),
          _buildToggle('الاهتزاز عند طلب جديد', _vibrationEnabled, (v) {
            setState(() => _vibrationEnabled = v);
          }),

          const Spacer(),

          // Save button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حفظ الإعدادات'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'حفظ الإعدادات',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildToggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
