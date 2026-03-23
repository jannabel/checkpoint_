import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/core/providers/language_provider.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:employee_checkpoint/core/theme/app_theme.dart';

class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.get('language')),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          // English Option
          ListTile(
            leading: const Icon(Icons.language, color: AppTheme.primary),
            title: Text(
              l10n.get('english'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: const Text('English'),
            trailing: currentLocale.languageCode == 'en'
                ? const Icon(Icons.check_circle, color: AppTheme.primary)
                : null,
            onTap: () {
              ref.read(languageProvider.notifier).setEnglish();
            },
          ),
          const Divider(),
          // Spanish Option
          ListTile(
            leading: const Icon(Icons.language, color: AppTheme.primary),
            title: Text(
              l10n.get('spanish'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: const Text('Español'),
            trailing: currentLocale.languageCode == 'es'
                ? const Icon(Icons.check_circle, color: AppTheme.primary)
                : null,
            onTap: () {
              ref.read(languageProvider.notifier).setSpanish();
            },
          ),
          const Divider(),
          const SizedBox(height: 24),
          // Info Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primary,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.get('language'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.get('language_info'),
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
