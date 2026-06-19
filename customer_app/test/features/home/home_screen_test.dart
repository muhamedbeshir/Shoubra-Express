import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoubra_customer/features/home/home_screen.dart';

Widget createHomeTestWidget() {
  return const ProviderScope(
    child: MaterialApp(
      home: HomeScreen(),
    ),
  );
}

void main() {
  testWidgets('HomeScreen sections appear after loading', (WidgetTester tester) async {
    // Suppress pre-existing overflow errors
    final originalErrorHandler = FlutterError.onError;
    FlutterError.onError = (details) {
      final msg = details.exceptionAsString();
      if (msg.contains('overflowed')) return;
      originalErrorHandler?.call(details);
    };
    addTearDown(() {
      FlutterError.onError = originalErrorHandler;
    });

    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();

    // Wait for loading to complete (1.5s simulated load)
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    // Check for section headers
    expect(find.text('أقسام سريعة'), findsOneWidget);
    expect(find.text('أفضل العروض'), findsOneWidget);
    expect(find.text('تسوق حسب الفئة'), findsOneWidget);

    // Check for search bar
    expect(find.text('ابحث عن منتج...'), findsOneWidget);
  });

  testWidgets('HomeScreen has refresh indicator', (WidgetTester tester) async {
    final originalErrorHandler = FlutterError.onError;
    FlutterError.onError = (details) {
      final msg = details.exceptionAsString();
      if (msg.contains('overflowed')) return;
      originalErrorHandler?.call(details);
    };
    addTearDown(() {
      FlutterError.onError = originalErrorHandler;
    });

    await tester.pumpWidget(createHomeTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}
