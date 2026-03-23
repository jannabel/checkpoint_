import 'dart:convert';
import 'package:employee_checkpoint/core/config/enviroment.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:employee_checkpoint/core/router/app_router.dart';
import 'package:employee_checkpoint/core/theme/app_theme.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:employee_checkpoint/core/providers/language_provider.dart';
import 'package:logger/logger.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final _logger = Logger();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  try {
    await Supabase.initialize(
      url: Enviroment.supabaseUrl,
      anonKey: Enviroment.supabaseAnonKey,
    );
  } catch (e, st) {
    _logger.e('Error initializing Supabase', error: e, stackTrace: st);
  }

  var route = dotenv.env['ROUTE'] == 'VISITOR' ? visitorsRoute : goRouter;

  runApp(
    ProviderScope(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: route,
      ),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: visitorsRoute,
      locale: currentLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

class ScaffoldWithNavBar extends ConsumerWidget {
  final Widget child;

  const ScaffoldWithNavBar({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: child,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Text(l10n.get('app_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => const LanguageSettingsBottomSheet(),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.black,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          height: 60,
          elevation: 0,
          backgroundColor: Colors.transparent,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.qr_code_scanner_outlined),
              selectedIcon: const Icon(Icons.qr_code_scanner),
              label: l10n.get('scan_qr_code'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.people_outline),
              selectedIcon: const Icon(Icons.people),
              label: l10n.get('employees'),
            ),
          ],
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                context.go('/admin/scan');
                break;
              case 1:
                context.go('/admin/employees');
                break;
            }
          },
          selectedIndex: _calculateSelectedIndex(context),
        ),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/employees')) {
      return 1;
    }
    return 0;
  }
}

class LanguageSettingsBottomSheet extends ConsumerWidget {
  const LanguageSettingsBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(languageProvider);
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.get('language'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // English Option
          ListTile(
            leading: const Icon(Icons.language, color: AppTheme.primary),
            title: Text(l10n.get('english')),
            trailing: currentLocale.languageCode == 'en'
                ? const Icon(Icons.check_circle, color: AppTheme.primary)
                : null,
            onTap: () {
              ref.read(languageProvider.notifier).setEnglish();
              Navigator.of(context).pop();
            },
          ),
          // Spanish Option
          ListTile(
            leading: const Icon(Icons.language, color: AppTheme.primary),
            title: Text(l10n.get('spanish')),
            trailing: currentLocale.languageCode == 'es'
                ? const Icon(Icons.check_circle, color: AppTheme.primary)
                : null,
            onTap: () {
              ref.read(languageProvider.notifier).setSpanish();
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class GoogleWalletPassButton extends StatelessWidget {
  final EmployeeModel employee;

  const GoogleWalletPassButton({super.key, required this.employee});

  Future<void> addPassToGoogleWallet(
      EmployeeModel employee, BuildContext context) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        'http://10.0.0.11:3000/wallet/generate-pass',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
        data: jsonEncode({
          'id': employee.id,
          'code': employee.code,
          'name': employee.name,
          'role': employee.position,
        }),
      );

      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300 &&
          response.data is String) {
        final jwt = response.data;
        final walletUrl = 'https://pay.google.com/gp/v/save/$jwt';

        final uri = Uri.parse(walletUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo abrir Google Wallet')),
          );
        }
      } else {
        throw Exception('Error al generar el pase');
      }
    } catch (e) {
      debugPrint('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          height: 60,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: const Icon(Icons.wallet),
            label: const Text("Add to Google Wallet"),
            onPressed: () => addPassToGoogleWallet(employee, context),
          ),
        ),
      ],
    );
  }
}
