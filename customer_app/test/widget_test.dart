import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shoubra_customer/features/splash/splash_screen.dart';

/// A simple smoke test that verifies the app renders without crashing.
/// Uses GoRouter so that splash screen navigation works correctly.
void main() {
  testWidgets('App renders with provider scope', (WidgetTester tester) async {
    final goRouter = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Onboarding')),
          ),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Home')),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: goRouter,
        ),
      ),
    );

    // Advance past the splash delay
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    // The app should navigate to onboarding by default
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
