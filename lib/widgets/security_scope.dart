import 'package:flutter/widgets.dart';

import '../services/security_settings.dart';

/// Даёт страницам доступ к [SecuritySettings] приложения.
///
/// Стоит в `MaterialApp.builder`, над навигатором, — виден со всех страниц.
class SecurityScope extends InheritedNotifier<SecuritySettings> {
  const SecurityScope({
    super.key,
    required SecuritySettings settings,
    required super.child,
  }) : super(notifier: settings);

  static SecuritySettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SecurityScope>();
    assert(scope != null, 'SecurityScope не найден');
    return scope!.notifier!;
  }
}
