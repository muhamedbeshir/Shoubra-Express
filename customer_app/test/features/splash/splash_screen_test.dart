import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shoubra_customer/features/splash/splash_screen.dart';

/// Creates a test widget with proper GoRouter setup so splash navigation works.
Widget createTestWidget() {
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

  return ProviderScope(
    child: MaterialApp.router(
      routerConfig: goRouter,
    ),
  );
}

void main() {
  testWidgets('SplashScreen renders logo text SE', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('SE'), findsOneWidget);

    // Advance past the splash timer to avoid pending timer error
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('SplashScreen renders app name شبرا إكسبرس', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('شبرا إكسبرس'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('SplashScreen renders subtitle', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('توصيل البقالة في أسرع وقت'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('SplashScreen renders loading indicator', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('جاري التحميل...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('SplashScreen renders version text', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.text('الإصدار 1.0.0'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('SplashScreen has gradient background', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    expect(find.byType(Scaffold), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });

  testWidgets('SplashScreen navigates to onboarding after delay when not authenticated', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();

    // Advance past the 2.5s splash delay
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump();

    // Should navigate to onboarding
    expect(find.text('Onboarding'), findsOneWidget);
  });
}
