import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/core/providers/language_provider.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:employee_checkpoint/core/theme/app_theme.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);

    // Determine icon color based on app bar background
    final appBarTheme = AppBarTheme.of(context);
    final isDarkAppBar = appBarTheme.backgroundColor == AppTheme.primary;
    const iconColor = AppTheme.primary;

    return IconButton(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: iconColor.withValues(alpha: 0.3)),
        ),
        child: Text(
          currentLocale.languageCode == 'en' ? '🇺🇸 ENGLISH' : '🇪🇸 ESPAÑOL',
          style: const TextStyle(
            color: iconColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
      onPressed: () {
        // Direct language toggle
        if (currentLocale.languageCode == 'en') {
          ref.read(languageProvider.notifier).setSpanish();
        } else {
          ref.read(languageProvider.notifier).setEnglish();
        }
      },
      tooltip: currentLocale.languageCode == 'en'
          ? 'Cambiar a Español'
          : 'Switch to English',
    );
  }
}
