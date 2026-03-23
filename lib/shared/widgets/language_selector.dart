import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/core/providers/language_provider.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:employee_checkpoint/core/theme/app_theme.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key, this.blur = false});
  final bool blur;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);
    final iconColor = blur ? Colors.white : AppTheme.primary;

    return IconButton(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: !blur ? iconColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: !blur
              ? Border.all(color: iconColor.withValues(alpha: 0.3))
              : Border.all(color: Colors.white),
        ),
        child: Text(
          currentLocale.languageCode == 'en' ? '🇺🇸 ENGLISH' : '🇪🇸 ESPAÑOL',
          style: TextStyle(
            color: !blur ? iconColor : Colors.white,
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
