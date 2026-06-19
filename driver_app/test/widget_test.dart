import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver_app/app.dart';
import 'package:driver_app/providers/auth_provider.dart';
import 'helpers/fake_flutter_secure_storage.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    final fakeStorage = FakeFlutterSecureStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          flutterSecureStorageProvider.overrideWithValue(fakeStorage),
        ],
        child: const ShoubraExpressApp(),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
