import 'package:keyring/l10n/app_localizations.dart';
import 'package:keyring/services/device_authenticator.dart';
import 'package:material_ui/material_ui.dart';

/// Обёртка для виджет-тестов: MaterialApp с локализацией.
Widget testApp({
  required Widget Function(BuildContext context, Widget child) builder,
  Widget home = const Scaffold(body: Text('СЕКРЕТ')),
  Locale locale = const Locale('ru'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => builder(context, child!),
    home: home,
  );
}

/// Проверка личности с заранее заданными ответами.
class FakeAuthenticator implements DeviceAuthenticator {
  FakeAuthenticator(this.outcomes);

  /// Ответы по очереди; последний повторяется.
  final List<AuthOutcome> outcomes;
  int calls = 0;
  final List<String> reasons = [];

  @override
  Future<AuthOutcome> authenticate(String reason) async {
    reasons.add(reason);
    final outcome = outcomes[calls < outcomes.length ? calls : outcomes.length - 1];
    calls++;
    return outcome;
  }
}
