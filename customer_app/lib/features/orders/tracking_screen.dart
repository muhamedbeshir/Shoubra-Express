import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';

// ────────────────────────────────────────────────────────────────
// Design System Tokens
// ────────────────────────────────────────────────────────────────
const Color _primary = Color(0xFF0F766E);
const Color _secondary = Color(0xFF10B981);
const Color _accent = Color(0xFFF97316);
const Color _background = Color(0xFFF8FAFC);
const Color _surface = Color(0xFFFFFFFF);
const Color _textPrimary = Color(0xFF111827);
const Color _textMuted = Color(0xFF6B7280);
const Color _borderColor = Color(0xFFE5E7EB);
const Color _warningColor = Color(0xFFF59E0B);

// ────────────────────────────────────────────────────────────────
// Helpers
// ────────────────────────────────────────────────────────────────
enum _StepStatus { completed, active, pending }

class _TimelineStep {
  final String title;
  final String subtitle;
  final String time;
  final _StepStatus status;

  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.status,
  });
}

List<_TimelineStep> _buildTimelineSteps(OrderStatus orderStatus) {
  final isCancelled = orderStatus == OrderStatus.cancelled || orderStatus == OrderStatus.refunded;

  if (isCancelled) {
    return [
      const _TimelineStep(
        title: 'تم إلغاء الطلب',
        subtitle: 'تم إلغاء الطلب',
        time: '--:--',
        status: _StepStatus.completed,
      ),
    ];
  }

  return [
    _TimelineStep(
      title: 'تم تأكيد الطلب',
      subtitle: 'تم استلام طلبك بنجاح',
      time: '--:--',
      status: orderStatus.index >= OrderStatus.confirmed.index
          ? _StepStatus.completed
          : orderStatus == OrderStatus.pending
              ? _StepStatus.active
              : _StepStatus.pending,
    ),
    _TimelineStep(
      title: 'جاري تجهيز الطلب',
      subtitle: 'يتم تحضير منتجاتك',
      time: '--:--',
      status: orderStatus.index >= OrderStatus.preparing.index
          ? _StepStatus.completed
          : orderStatus == OrderStatus.preparing
              ? _StepStatus.active
              : OrderStatus.confirmed.index >= OrderStatus.confirmed.index && orderStatus != OrderStatus.pending
                  ? _StepStatus.pending
                  : _StepStatus.pending,
    ),
    _TimelineStep(
      title: 'جاري التوصيل',
      subtitle: 'المندوب في طريقه إليك',
      time: '--:--',
      status: orderStatus.index >= OrderStatus.outForDelivery.index
          ? _StepStatus.completed
          : orderStatus == OrderStatus.outForDelivery
              ? _StepStatus.active
              : _StepStatus.pending,
    ),
    _TimelineStep(
      title: 'تم التوصيل',
      subtitle: 'تم تسليم الطلب',
      time: '--:--',
      status: orderStatus == OrderStatus.delivered
          ? _StepStatus.completed
          : _StepStatus.pending,
    ),
  ];
}

String _statusLabel(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return 'قيد الانتظار';
    case OrderStatus.confirmed:
      return 'تم التأكيد';
    case OrderStatus.preparing:
      return 'جاري التحضير';
    case OrderStatus.outForDelivery:
      return 'جاري التوصيل';
    case OrderStatus.delivered:
      return 'تم التوصيل';
    case OrderStatus.cancelled:
      return 'ملغية';
    case OrderStatus.refunded:
      return 'مسترجع';
  }
}

// ────────────────────────────────────────────────────────────────
// Tracking Screen
// ────────────────────────────────────────────────────────────────
class TrackingScreen extends ConsumerStatefulWidget {
  final String orderId;

  const TrackingScreen({super.key, required this.orderId});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(orderProvider.notifier).getOrder(int.parse(widget.orderId));
    });
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);

    if (orderState.isLoading && orderState.selectedOrder == null) {
      return Scaffold(
        backgroundColor: _background,
        appBar: _buildAppBar(context),
        body: const Center(child: CircularProgressIndicator(color: _primary)),
      );
    }

    final order = orderState.selectedOrder;
    final orderStatus = order?.status ?? OrderStatus.pending;
    final timelineSteps = _buildTimelineSteps(orderStatus);

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildOrderHeader(order, orderStatus),
            const SizedBox(height: 16),
            _buildMapPlaceholder(),
            const SizedBox(height: 16),
            _buildTimelineSection(timelineSteps),
            const SizedBox(height: 16),
            _buildDriverCard(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _surface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      leading: IconButton(
        icon: const Icon(Icons.arrow_forward_ios, color: _textPrimary, size: 20),
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'تتبع الطلب',
        style: TextStyle(
          color: _textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Container(color: _borderColor, height: 0.5),
      ),
    );
  }

  Widget _buildOrderHeader(OrderModel? order, OrderStatus orderStatus) {
    final displayId = order?.orderNumber.isNotEmpty == true
        ? order!.orderNumber
        : widget.orderId;
    final storeName = order?.storeName ?? 'سوبر ماركت شبرا';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'طلب #$displayId',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    storeName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _textMuted,
                    ),
                  ),
                ],
              ),
            ),
            _StatusPill(
              label: _statusLabel(orderStatus),
              color: orderStatus == OrderStatus.cancelled
                  ? const Color(0xFFEF4444)
                  : _primary,
              backgroundColor: (orderStatus == OrderStatus.cancelled
                      ? const Color(0xFFEF4444)
                      : _primary)
                  .withValues(alpha: 0.1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _surface,
        border: Border.all(color: _borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Map background pattern
          Positioned.fill(
            child: CustomPaint(
              painter: _MapGridPainter(),
            ),
          ),

          // Store pin
          Positioned(
            top: 40,
            right: 60,
            child: _buildMapPin(
              icon: Icons.store_outlined,
              label: 'المتجر',
              color: _primary,
            ),
          ),

          // Route line
          CustomPaint(
            painter: _RouteLinePainter(),
            child: const SizedBox.expand(),
          ),

          // Customer pin
          Positioned(
            bottom: 40,
            left: 50,
            child: _buildMapPin(
              icon: Icons.person_pin_circle_outlined,
              label: 'أنت هنا',
              color: _accent,
            ),
          ),

          // Center indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.my_location, size: 14, color: _primary),
                const SizedBox(width: 6),
                const Text(
                  'خريطة الموقع',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPin({required IconData icon, required String label, required Color color}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Icon(icon, color: color, size: 28),
        if (color == _accent)
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }

  Widget _buildTimelineSection(List<_TimelineStep> timelineSteps) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'حالة الطلب',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            ...timelineSteps.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              final isLast = index == timelineSteps.length - 1;
              return _TimelineItem(
                step: step,
                isLast: isLast,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'بيانات المندوب',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                // Avatar with initial
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_primary, _primary.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      'أ',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Driver info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'أحمد محمد',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: _warningColor),
                          const SizedBox(width: 4),
                          const Text(
                            '٤.٨',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(١٢٣ تقييم)',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Action buttons
                _CircleActionButton(
                  icon: Icons.phone_outlined,
                  color: _secondary,
                  onTap: () => _showSnackbar('جاري الاتصال...'),
                ),
                const SizedBox(width: 8),
                _CircleActionButton(
                  icon: Icons.chat_outlined,
                  color: _primary,
                  onTap: () => _showSnackbar('فتح المحادثة...'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Phone number
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 16, color: _textMuted),
                  const SizedBox(width: 8),
                  const Text(
                    '٠١٠٠١٢٣٤٥٦٧',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _textPrimary,
                      letterSpacing: 1,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _showSnackbar('تم نسخ الرقم'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.copy, size: 13, color: _primary),
                          SizedBox(width: 4),
                          Text(
                            'نسخ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Status Pill
// ────────────────────────────────────────────────────────────────
class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Timeline Item
// ────────────────────────────────────────────────────────────────
class _TimelineItem extends StatelessWidget {
  final _TimelineStep step;
  final bool isLast;

  const _TimelineItem({required this.step, required this.isLast});

  Color get _indicatorColor {
    switch (step.status) {
      case _StepStatus.completed:
        return _secondary;
      case _StepStatus.active:
        return _primary;
      case _StepStatus.pending:
        return _borderColor;
    }
  }

  Color get _textColor {
    switch (step.status) {
      case _StepStatus.completed:
      case _StepStatus.active:
        return _textPrimary;
      case _StepStatus.pending:
        return _textMuted.withValues(alpha: 0.5);
    }
  }

  Color get _subtitleColor {
    switch (step.status) {
      case _StepStatus.completed:
      case _StepStatus.active:
        return _textMuted;
      case _StepStatus.pending:
        return _textMuted.withValues(alpha: 0.3);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline indicator column
            SizedBox(
              width: 32,
              child: Column(
                children: [
                  Container(
                    width: step.status == _StepStatus.active ? 16 : 12,
                    height: step.status == _StepStatus.active ? 16 : 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: step.status == _StepStatus.active ? _primary : _indicatorColor,
                      border: step.status == _StepStatus.active
                          ? Border.all(color: _primary.withValues(alpha: 0.3), width: 3)
                          : null,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: _indicatorColor.withValues(
                          alpha: step.status == _StepStatus.pending ? 0.3 : 0.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: step.status == _StepStatus.active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _textColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            step.subtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: _subtitleColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      step.time,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Circle Action Button
// ────────────────────────────────────────────────────────────────
class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Map Grid Painter
// ────────────────────────────────────────────────────────────────
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE5E7EB).withValues(alpha: 0.4)
      ..strokeWidth = 0.5;

    const gridSize = 30.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Road-like thick lines
    final roadPaint = Paint()
      ..color = const Color(0xFFE5E7EB).withValues(alpha: 0.3)
      ..strokeWidth = 2;

    // Main horizontal road
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      roadPaint,
    );

    // Main vertical road
    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ────────────────────────────────────────────────────────────────
// Route Line Painter
// ────────────────────────────────────────────────────────────────
class _RouteLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _primary.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // S-curve from store (top-right) to customer (bottom-left)
    path.moveTo(size.width * 0.7, size.height * 0.25);
    path.cubicTo(
      size.width * 0.75, size.height * 0.35,
      size.width * 0.3, size.height * 0.45,
      size.width * 0.3, size.height * 0.75,
    );

    canvas.drawPath(path, paint);

    // Dashed dots along the route
    final dotPaint = Paint()
      ..color = _primary.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    for (double t = 0.1; t < 0.9; t += 0.08) {
      final metric = path.computeMetrics().first;
      final tangent = metric.getTangentForOffset(metric.length * t);
      if (tangent != null) {
        canvas.drawCircle(tangent.position, 3, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
