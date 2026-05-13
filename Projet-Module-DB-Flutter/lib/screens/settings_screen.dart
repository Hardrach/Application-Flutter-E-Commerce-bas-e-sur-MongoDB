import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<ThemeProvider, LanguageProvider, AuthProvider>(
      builder: (context, themeProvider, languageProvider, authProvider, child) {
        // Fallback if localization is not ready (should not happen if main is wrapped correctly)
        final localizations = AppLocalizations.of(context);
        if (localizations == null) return const SizedBox();

        return Scaffold(
          appBar: AppBar(
            title: Text(localizations.settings),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.generalSettings,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(localizations.darkMode),
                        value: themeProvider.isDarkMode,
                        secondary: Icon(
                          themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          color: Theme.of(context).primaryColor,
                        ),
                        onChanged: (bool value) {
                          themeProvider.toggleTheme(value);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(localizations.notifications),
                        value: true,
                        onChanged: (bool value) {
                          // TODO: Implement notifications logic
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: Text(localizations.language),
                        subtitle: Text(languageProvider.locale.languageCode == 'en' ? 'English' : 'Français'),
                        leading: const Icon(Icons.language),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          languageProvider.toggleLanguage();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  localizations.support,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.help_outline),
                        title: Text(localizations.helpCenter),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(localizations.helpCenter),
                              content: const Text(
                                'For support inquiries, please contact:\n\nsupport@ecommerce.com\n\n+1-800-ECOMM-HELP',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Close'),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: Text(localizations.aboutUs),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: localizations.appTitle,
                            applicationVersion: '1.0.1+1',
                            applicationLegalese: '© 2026 E-Commerce Inc.',
                            children: [
                              const SizedBox(height: 24),
                              const Text('A premium shopping experience built with Flutter.'),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
