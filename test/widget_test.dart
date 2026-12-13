import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/main.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:keyring/services/security_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('приложение стартует запертым', (WidgetTester tester) async {
    final auth = FakeAuthenticator([AuthOutcome.failed]);
    await tester.pumpWidget(
      MyApp(
        initialDark: false,
        initialLocale: const Locale('ru'),
        security: SecuritySettings(authenticator: auth),
        openStorage: () async {},
      ),
    );
    await tester.pumpAndSettle();

    expect(auth.calls, 1);
    expect(find.text('Ключница заблокирована'), findsOneWidget);
  });

  testWidgets('английский интерфейс экрана блокировки', (tester) async {
    await tester.pumpWidget(
      MyApp(
        initialDark: false,
        initialLocale: const Locale('en'),
        security: SecuritySettings(
          authenticator: FakeAuthenticator([AuthOutcome.failed]),
        ),
        openStorage: () async {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keyring is locked'), findsOneWidget);
    expect(find.text('Unlock'), findsOneWidget);
  });
}
