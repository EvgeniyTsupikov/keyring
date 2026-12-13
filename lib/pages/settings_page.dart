import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../l10n/app_localizations.dart';
import '../services/app_prefs.dart';
import '../services/database_helper.dart';
import 'backup_page.dart';
import 'debug_log_page.dart';
import 'security_settings_page.dart';

class SettingsPage extends StatefulWidget {
  final ValueChanged<bool>? onThemeChanged;
  final ValueChanged<Locale>? onLanguageChanged;

  const SettingsPage({super.key, this.onThemeChanged, this.onLanguageChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = AppPrefs.defaultDark;
  String _currentLanguage = 'ru';
  Map<String, int> _statistics = {
    'credentials': 0,
    'folders': 0,
    'sites': 0,
  };
  String _appVersion = '1.1.0';

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadStatistics();
    _loadAppVersion();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool(AppPrefs.darkThemeKey) ?? AppPrefs.defaultDark;
      _currentLanguage = prefs.getString(AppPrefs.languageKey) ?? AppPrefs.defaultLanguage;
    });
  }

  Future<void> _loadStatistics() async {
    final dbHelper = DatabaseHelper();
    final stats = await dbHelper.getStatistics();
    setState(() {
      _statistics = stats;
    });
  }

  Future<void> _loadAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = packageInfo.version;
      });
    } catch (e) {
      // Если не удалось получить версию, используем версию из pubspec.yaml
      setState(() {
        _appVersion = '1.1.0';
      });
    }
  }

  Future<void> _toggleTheme(bool value) async {
    setState(() {
      _isDarkMode = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppPrefs.darkThemeKey, value);
    widget.onThemeChanged?.call(value);
  }

  Future<void> _changeLanguage(String languageCode) async {
    setState(() {
      _currentLanguage = languageCode;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppPrefs.languageKey, languageCode);
    final locale = Locale(languageCode);
    widget.onLanguageChanged?.call(locale);
  }

  @override
  Widget build(BuildContext context) {
    final isRussian = _currentLanguage == 'ru';
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isRussian ? 'Настройки' : 'Settings'),
      ),
      body: ListView(
        children: [
          // Тема
          ListTile(
            leading: const Icon(Icons.palette),
            title: Text(isRussian ? 'Тема' : 'Theme'),
            subtitle: Text(_isDarkMode 
                ? (isRussian ? 'Темная' : 'Dark')
                : (isRussian ? 'Светлая' : 'Light')),
            trailing: Switch(
              value: _isDarkMode,
              onChanged: _toggleTheme,
            ),
          ),
          const Divider(),
          
          // Язык
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(isRussian ? 'Язык' : 'Language'),
            subtitle: Text(_currentLanguage == 'ru' ? 'Русский' : 'English'),
            trailing: DropdownButton<String>(
              value: _currentLanguage,
              items: const [
                DropdownMenuItem(
                  value: 'ru',
                  child: Text('Русский'),
                ),
                DropdownMenuItem(
                  value: 'en',
                  child: Text('English'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  _changeLanguage(value);
                }
              },
            ),
          ),
          const Divider(),
          
          // Статистика
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRussian ? 'Статистика' : 'Statistics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _StatisticItem(
                  icon: Icons.lock,
                  label: isRussian ? 'Учетных записей' : 'Credentials',
                  value: _statistics['credentials']?.toString() ?? '0',
                ),
                const SizedBox(height: 8),
                _StatisticItem(
                  icon: Icons.folder,
                  label: isRussian ? 'Папок' : 'Folders',
                  value: _statistics['folders']?.toString() ?? '0',
                ),
                const SizedBox(height: 8),
                _StatisticItem(
                  icon: Icons.link,
                  label: isRussian ? 'Сайтов' : 'Sites',
                  value: _statistics['sites']?.toString() ?? '0',
                ),
              ],
            ),
          ),
          const Divider(),
          
          // Безопасность
          ListTile(
            leading: const Icon(Icons.security),
            title: Text(AppLocalizations.of(context).securityTitle),
            subtitle: Text(AppLocalizations.of(context).securitySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SecuritySettingsPage()),
            ),
          ),
          const Divider(),

          // Резервная копия
          ListTile(
            leading: const Icon(Icons.import_export),
            title: Text(AppLocalizations.of(context).backupTitle),
            subtitle: Text(AppLocalizations.of(context).backupSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BackupPage()),
              );
              // После импорта меняется статистика.
              _loadStatistics();
            },
          ),
          const Divider(),

          // Для разработчика
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              AppLocalizations.of(context).developerTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(AppLocalizations.of(context).debugLogTitle),
            subtitle: Text(AppLocalizations.of(context).debugLogSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DebugLogPage(header: 'Keyring $_appVersion'),
              ),
            ),
          ),
          const Divider(),

          // О приложении
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(isRussian ? 'О приложении' : 'About'),
            subtitle: Text(isRussian 
                ? 'Версия $_appVersion'
                : 'Version $_appVersion'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: isRussian ? 'Ключница' : 'Keyring',
                applicationVersion: _appVersion,
                applicationIcon: const Icon(Icons.lock, size: 48),
                children: [
                  Text(isRussian 
                      ? 'Приложение для безопасного хранения логинов и паролей.'
                      : 'Application for secure storage of usernames and passwords.'),
                  // Указание авторства и лицензии обязательно (GPL-3.0, п. 7(b)).
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(context).aboutAuthor),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).aboutLicense),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatisticItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ],
    );
  }
}
