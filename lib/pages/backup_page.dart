import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/backup_files.dart';
import '../services/backup_service.dart';
import '../services/database_helper.dart';
import '../services/debug_log.dart';
import '../widgets/confirm_identity.dart';
import '../widgets/security_scope.dart';

/// Настройки → Резервная копия: экспорт и импорт через зашифрованный файл.
class BackupPage extends StatelessWidget {
  const BackupPage({
    super.key,
    this.files = const PlatformBackupFiles(),
    this.service = const BackupService(),
    this.collect,
    this.restore,
    this.clock = DateTime.now,
  });

  final BackupFiles files;
  final BackupService service;

  /// Сбор данных для экспорта; по умолчанию — из [DatabaseHelper].
  final Future<ExportSnapshot> Function()? collect;

  /// Добавление данных при импорте; по умолчанию — в [DatabaseHelper].
  final Future<ImportResult> Function(BackupData data)? restore;
  final DateTime Function() clock;

  Future<ExportSnapshot> _collect() =>
      collect?.call() ?? service.collect(DatabaseHelper());

  Future<ImportResult> _restore(BackupData data) =>
      restore?.call(data) ?? service.restore(DatabaseHelper(), data);

  /// Долгая операция с крутилкой поверх экрана.
  static Future<T> _busy<T>(
    BuildContext context,
    Future<T> Function() work,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(AppLocalizations.of(context).pleaseWait)),
            ],
          ),
        ),
      ),
    );
    try {
      return await work();
    } finally {
      navigator.pop();
    }
  }

  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final settings = SecurityScope.of(context);

    if (!await confirmIdentity(context, settings, reason: l10n.exportReason)) {
      return;
    }
    if (!context.mounted) return;
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _PasswordDialog(confirm: true),
    );
    if (password == null || !context.mounted) return;
    final share = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: Text(l10n.exportSave),
              onTap: () => Navigator.pop(context, false),
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: Text(l10n.exportShare),
              onTap: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ),
    );
    if (share == null || !context.mounted) return;

    try {
      final snapshot = await _collect();
      if (snapshot.data.credentials.isEmpty && snapshot.data.folders.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportEmpty)));
        return;
      }
      if (!context.mounted) return;
      final bytes = await _busy(
        context,
        () => service.encrypt(snapshot.data, password),
      );
      final name = BackupService.fileName(clock());
      if (share) {
        await files.share(name, bytes, subject: name);
        DebugLog.instance.add('Экспорт: файл отправлен');
      } else {
        if (!await files.save(name, bytes)) return;
        DebugLog.instance.add('Экспорт: файл сохранён');
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved)));
      }
      if (snapshot.unreadable > 0) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.exportSkipped(snapshot.unreadable))),
        );
      }
    } catch (e) {
      DebugLog.instance.error('Экспорт', e);
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }

  Future<void> _import(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final Uint8List? picked;
      try {
        picked = await files.pick();
      } on BackupFileTooLargeException {
        messenger.showSnackBar(SnackBar(content: Text(l10n.importTooLarge)));
        return;
      }
      final bytes = picked;
      if (bytes == null || !context.mounted) return;
      if (bytes.length > maxBackupBytes) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.importTooLarge)));
        return;
      }
      final password = await showDialog<String>(
        context: context,
        builder: (_) => const _PasswordDialog(confirm: false),
      );
      if (password == null || !context.mounted) return;

      final BackupData data;
      try {
        data = await _busy(context, () => service.decrypt(bytes, password));
      } on BackupWrongPasswordException {
        DebugLog.instance.add('Импорт: неверный пароль');
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.importWrongPassword)),
        );
        return;
      } on BackupFormatException catch (e) {
        DebugLog.instance.error('Импорт', e);
        messenger.showSnackBar(SnackBar(content: Text(l10n.importBadFile)));
        return;
      }
      if (!context.mounted) return;

      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.importTitle),
          content: Text(
            l10n.importConfirm(data.credentials.length, data.folders.length),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.importAdd),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;

      final result = await _busy(context, () => _restore(data));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.importDone(
              result.credentialsAdded,
              result.foldersAdded,
              result.duplicatesSkipped,
            ),
          ),
        ),
      );
    } catch (e) {
      DebugLog.instance.error('Импорт', e);
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.backupDescription,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: Text(l10n.exportTitle),
            subtitle: Text(l10n.exportSubtitle),
            onTap: () => _export(context),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: Text(l10n.importTitle),
            subtitle: Text(l10n.importSubtitle),
            onTap: () => _import(context),
          ),
        ],
      ),
    );
  }
}

/// Ввод пароля копии: при экспорте — с повтором и проверкой длины.
class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.confirm});

  final bool confirm;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.confirm ? l10n.backupPasswordTitle : l10n.importPasswordTitle,
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.confirm) ...[
              Text(l10n.backupPasswordHint),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _password,
              obscureText: _obscure,
              autofocus: true,
              enableSuggestions: false,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.backupPasswordField,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) {
                final text = v ?? '';
                if (text.isEmpty) return l10n.backupPasswordEmpty;
                if (widget.confirm &&
                    text.length < BackupService.minPasswordLength) {
                  return l10n.backupPasswordTooShort;
                }
                return null;
              },
              onFieldSubmitted: widget.confirm ? null : (_) => _submit(),
            ),
            if (widget.confirm)
              TextFormField(
                controller: _repeat,
                obscureText: _obscure,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.backupPasswordRepeat,
                ),
                validator: (v) =>
                    v != _password.text ? l10n.backupPasswordMismatch : null,
                onFieldSubmitted: (_) => _submit(),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.next)),
      ],
    );
  }
}
