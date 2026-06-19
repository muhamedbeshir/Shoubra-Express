import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class WalletTransaction {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String date;
  final String amount;
  final bool isCredit;

  WalletTransaction({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.date,
    required this.amount,
    required this.isCredit,
  });
}

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  static final List<WalletTransaction> _transactions = [
    WalletTransaction(
      icon: Icons.arrow_upward,
      iconColor: AppColors.success,
      iconBgColor: AppColors.successContainer,
      title: 'إيداع',
      date: '١٥ يونيو ٢٠٢٦',
      amount: '+200 ج.م',
      isCredit: true,
    ),
    WalletTransaction(
      icon: Icons.arrow_downward,
      iconColor: AppColors.error,
      iconBgColor: AppColors.errorContainer,
      title: 'طلب #28580',
      date: '١٤ يونيو ٢٠٢٦',
      amount: '-25 ج.م',
      isCredit: false,
    ),
    WalletTransaction(
      icon: Icons.arrow_upward,
      iconColor: AppColors.success,
      iconBgColor: AppColors.successContainer,
      title: 'استرداد',
      date: '١٢ يونيو ٢٠٢٦',
      amount: '+15 ج.م',
      isCredit: true,
    ),
    WalletTransaction(
      icon: Icons.arrow_downward,
      iconColor: AppColors.error,
      iconBgColor: AppColors.errorContainer,
      title: 'طلب #28570',
      date: '١٠ يونيو ٢٠٢٦',
      amount: '-52 ج.م',
      isCredit: false,
    ),
    WalletTransaction(
      icon: Icons.arrow_upward,
      iconColor: AppColors.success,
      iconBgColor: AppColors.successContainer,
      title: 'مكافأة دعوة',
      date: '٨ يونيو ٢٠٢٦',
      amount: '+20 ج.م',
      isCredit: true,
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
          'المحفظة',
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
            _buildBalanceCard(context),
            const SizedBox(height: 20),
            _buildActionButtons(context),
            const SizedBox(height: 28),
            _buildTransactionsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'الرصيد الحالي',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '250 ج.م',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 40,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                'شحن المحفظة',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'سحب',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'أحدث الحركات',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        ...List.generate(_transactions.length, (index) {
          final tx = _transactions[index];
          return Padding(
            padding: EdgeInsets.only(bottom: index < _transactions.length - 1 ? 8 : 0),
            child: _buildTransactionItem(context, tx),
          );
        }),
      ],
    );
  }

  Widget _buildTransactionItem(BuildContext context, WalletTransaction tx) {
    return Container(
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: tx.iconBgColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(tx.icon, color: tx.iconColor, size: 22),
        ),
        title: Text(
          tx.title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Text(
          tx.date,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
        trailing: Text(
          tx.amount,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: tx.isCredit ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}
