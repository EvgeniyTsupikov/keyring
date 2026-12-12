import 'package:flutter_test/flutter_test.dart';
import 'package:keyring/main.dart';
import 'package:keyring/services/app_prefs.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:keyring/services/security_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget app(FakeAuthenticator auth, {bool onboardingDone = false}) => MyApp(
    initialDark: AppPrefs.defaultDark,
    initialLocale: const Locale(AppPrefs.defaultLanguage),
    onboardingDone: onboardingDone,
    security: SecuritySettings(authenticator: auth),
    openStorage: () async {},
  );

  ThemeMode themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('первый запуск: окно приветствия, тёмная тема, без проверки', (
    tester,
  ) async {
    final auth = FakeAuthenticator([AuthOutcome.failed]);
    await tester.pumpWidget(app(auth));
    await tester.pumpAndSettle();

    expect(find.text('Добро пожаловать в Ключницу'), findsOneWidget);
    expect(themeMode(tester), ThemeMode.dark);
    // До нажатия «Начать» блокировка не запрашивается.
    expect(auth.calls, 0);
  });

  testWidgets('язык и тема меняются сразу и сохраняются по «Начать»', (
    tester,
  ) async {
    final auth = FakeAuthenticator([AuthOutcome.failed]);
    await tester.pumpWidget(app(auth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Keyring'), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(themeMode(tester), ThemeMode.light);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AppPrefs.onboardingDoneKey), isTrue);
    expect(prefs.getBool(AppPrefs.darkThemeKey), isFalse);
    expect(prefs.getString(AppPrefs.languageKey), 'en');

    // Дальше — обычный вход с блокировкой.
    expect(find.text('Welcome to Keyring'), findsNothing);
    expect(auth.calls, 1);
    expect(find.text('Keyring is locked'), findsOneWidget);
  });

  testWidgets('повторный запуск: окна приветствия нет', (tester) async {
    await tester.pumpWidget(
      app(FakeAuthenticator([AuthOutcome.failed]), onboardingDone: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Добро пожаловать в Ключницу'), findsNothing);
    expect(find.text('Ключница заблокирована'), findsOneWidget);
  });
}
