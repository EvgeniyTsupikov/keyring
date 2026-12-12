import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../services/app_prefs.dart';

/// Окно первого запуска: короткое описание, выбор языка и темы.
///
/// Язык и тема применяются сразу, через [onLanguageChanged] и
/// [onThemeChanged]; кнопка «Начать» сохраняет выбор и вызывает [onDone].
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.isDark,
    required this.locale,
    required this.onThemeChanged,
    required this.onLanguageChanged,
    required this.onDone,
  });

  final bool isDark;
  final Locale locale;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<Locale> onLanguageChanged;
  final VoidCallback onDone;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppPrefs.darkThemeKey, isDark);
    await prefs.setString(AppPrefs.languageKey, locale.languageCode);
    await prefs.setBool(AppPrefs.onboardingDoneKey, true);
    onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                Icon(Icons.lock, size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  l10n.onboardingTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(l10n.onboardingDescription, textAlign: TextAlign.center),
                const SizedBox(height: 32),
                Text(l10n.languageLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    // Названия языков — на самих языках, не переводятся.
                    ButtonSegment(value: 'ru', label: Text('Русский')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {locale.languageCode},
                  onSelectionChanged: (value) =>
                      onLanguageChanged(Locale(value.single)),
                ),
                const SizedBox(height: 24),
                Text(l10n.themeLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.dark_mode),
                      label: Text(l10n.themeDark),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.light_mode),
                      label: Text(l10n.themeLight),
                    ),
                  ],
                  selected: {isDark},
                  onSelectionChanged: (value) => onThemeChanged(value.single),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: _finish,
                  child: Text(l10n.onboardingStart),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.onboardingSettingsHint,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
