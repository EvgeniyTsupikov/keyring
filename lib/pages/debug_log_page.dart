import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/debug_log.dart';

/// Настройки → Для разработчика → Журнал отладки.
class DebugLogPage extends StatelessWidget {
  const DebugLogPage({super.key, this.log, this.header = ''});

  /// Журнал; по умолчанию — общий журнал приложения.
  final DebugLog? log;

  /// Первая строка при копировании (версия приложения и т. п.).
  final String header;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final journal = log ?? DebugLog.instance;
    return ListenableBuilder(
      listenable: journal,
      builder: (context, _) {
        final entries = journal.entries;
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.debugLogTitle),
            actions: [
              IconButton(
                tooltip: l10n.debugLogCopy,
                icon: const Icon(Icons.copy),
                onPressed: entries.isEmpty
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await Clipboard.setData(
                          ClipboardData(text: journal.export(header: header)),
                        );
                        messenger.showSnackBar(
                          SnackBar(content: Text(l10n.debugLogCopied)),
                        );
                      },
              ),
              IconButton(
                tooltip: l10n.debugLogClear,
                icon: const Icon(Icons.delete_outline),
                onPressed: entries.isEmpty ? null : journal.clear,
              ),
            ],
          ),
          body: entries.isEmpty
              ? Center(child: Text(l10n.debugLogEmpty))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 8),
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    return SelectableText(
                      e.toString(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: e.isError ? theme.colorScheme.error : null,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
