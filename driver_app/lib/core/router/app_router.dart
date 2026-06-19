import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/home/driver_home_screen.dart';
import '../../features/orders/incoming_orders_screen.dart';
import '../../features/orders/order_details_screen.dart';
import '../../features/orders/navigation_screen.dart';
import '../../features/earnings/earnings_screen.dart';
import '../../features/earnings/wallet_screen.dart';
import '../../features/earnings/withdraw_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/documents_screen.dart';
import '../../features/profile/performance_screen.dart';
import '../../features/profile/notification_settings_screen.dart';
import '../../features/profile/settings_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const DriverHomeScreen(),
      ),
      GoRoute(
        path: '/incoming-orders',
        name: 'incomingOrders',
        builder: (context, state) => const IncomingOrdersScreen(),
      ),
      GoRoute(
        path: '/order-details',
        name: 'orderDetails',
        builder: (context, state) {
          final orderId = state.uri.queryParameters['id'] ?? '';
          return OrderDetailsScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/navigation',
        name: 'navigation',
        builder: (context, state) => const NavigationScreen(),
      ),
      GoRoute(
        path: '/earnings',
        name: 'earnings',
        builder: (context, state) => const EarningsScreen(),
      ),
      GoRoute(
        path: '/wallet',
        name: 'wallet',
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: '/withdraw',
        name: 'withdraw',
        builder: (context, state) => const WithdrawScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/documents',
        name: 'documents',
        builder: (context, state) => const DocumentsScreen(),
      ),
      GoRoute(
        path: '/performance',
        name: 'performance',
        builder: (context, state) => const PerformanceScreen(),
      ),
      GoRoute(
        path: '/notification-settings',
        name: 'notificationSettings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
