import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Запись журнала отладки.
class DebugLogEntry {
  DebugLogEntry(this.time, this.message, {this.isError = false});

  final DateTime time;
  final String message;
  final bool isError;

  @override
  String toString() {
    String two(int v) => v.toString().padLeft(2, '0');
    final t =
        '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
    return '$t ${isError ? 'E' : 'I'} $message';
  }
}

/// Журнал отладки в памяти (экран «Для разработчика → Журнал отладки»).
///
/// Только события и ошибки приложения. **Никогда не писать сюда** пароли,
/// логины, названия записей, заметки и PIN-коды. Журнал живёт до закрытия
/// приложения и никуда не отправляется.
class DebugLog extends ChangeNotifier {
  DebugLog._();

  static final DebugLog instance = DebugLog._();

  /// Сколько последних записей хранить.
  static const int maxEntries = 500;

  /// Длина сообщения об ошибке в журнале: длинные тексты обрезаются.
  static const int maxErrorLength = 300;

  final ListQueue<DebugLogEntry> _entries = ListQueue();

  /// Записи, новые первыми.
  List<DebugLogEntry> get entries => _entries.toList().reversed.toList();

  void add(String message) => _push(DebugLogEntry(DateTime.now(), message));

  /// Ошибка: тип и начало текста, без подробностей, которые могли бы
  /// содержать пользовательские данные.
  void error(String context, Object error) {
    var text = error.toString().split('\n').first;
    if (text.length > maxErrorLength) {
      text = '${text.substring(0, maxErrorLength)}…';
    }
    _push(
      DebugLogEntry(
        DateTime.now(),
        '$context: ${error.runtimeType}: $text',
        isError: true,
      ),
    );
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }

  /// Весь журнал одним текстом (для «Копировать»), новые записи первыми.
  String export({String header = ''}) {
    final lines = entries.map((e) => e.toString()).join('\n');
    return header.isEmpty ? lines : '$header\n$lines';
  }

  void _push(DebugLogEntry entry) {
    _entries.addLast(entry);
    while (_entries.length > maxEntries) {
      _entries.removeFirst();
    }
    if (kDebugMode) debugPrint('[keyring] $entry');
    notifyListeners();
  }
}
