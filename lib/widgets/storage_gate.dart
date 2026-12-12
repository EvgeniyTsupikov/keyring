import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/database_helper.dart';
import '../services/debug_log.dart';
import '../services/encryption_service.dart';

/// Открывает хранилище и ключ шифрования.
///
/// Порядок важен: сначала база, чтобы знать, есть ли записи, — без ключа при
/// существующих записях новый ключ создавать нельзя.
Future<void> openStorageDefault() async {
  final log = DebugLog.instance;
  try {
    final db = DatabaseHelper();
    await db.init();
    await EncryptionService().initialize(hasEncryptedData: db.hasCredentials);
    log.add('Хранилище открыто');
  } catch (e) {
    log.error('Открытие хранилища', e);
    rethrow;
  }
}

/// Показывает [builder], когда хранилище открыто, а при ошибке — экран с
/// объяснением и кнопкой «Повторить». Данные при ошибке не трогаются.
class StorageGate extends StatefulWidget {
  const StorageGate({
    super.key,
    required this.builder,
    this.open = openStorageDefault,
  });

  final WidgetBuilder builder;
  final Future<void> Function() open;

  @override
  State<StorageGate> createState() => _StorageGateState();
}

class _StorageGateState extends State<StorageGate> {
  late Future<void> _opening;

  @override
  void initState() {
    super.initState();
    _opening = widget.open();
  }

  void _retry() {
    setState(() {
      _opening = widget.open();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _opening,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return _StorageErrorScreen(
            keyMissing: snapshot.error is EncryptionKeyMissingException,
            onRetry: _retry,
          );
        }
        return widget.builder(context);
      },
    );
  }
}

class _StorageErrorScreen extends StatelessWidget {
  const _StorageErrorScreen({required this.keyMissing, required this.onRetry});

  final bool keyMissing;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  keyMissing ? l10n.keyMissingTitle : l10n.storageOpenErrorTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  keyMissing ? l10n.keyMissingBody : l10n.storageOpenErrorBody,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onRetry,
                  child: Text(l10n.retryButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
