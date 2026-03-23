import 'package:employee_checkpoint/features/visitors/providers/employee_provider.dart';
import 'package:employee_checkpoint/features/visitors/providers/visit_type_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:employee_checkpoint/core/theme/app_theme.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:employee_checkpoint/shared/widgets/language_selector.dart';

class VisitorOnboardingScreen extends ConsumerStatefulWidget {
  const VisitorOnboardingScreen({super.key});

  @override
  ConsumerState<VisitorOnboardingScreen> createState() =>
      _VisitorOnboardingScreenState();
}

class _VisitorOnboardingScreenState
    extends ConsumerState<VisitorOnboardingScreen>
    with TickerProviderStateMixin {
  List<OnboardingStep> _getSteps(AppLocalizations l10n) {
    return [
      OnboardingStep(
        title: l10n.get('personal_information'),
        description: l10n.get('provide_details'),
        icon: Icons.person_outline,
        color: const Color(0xFF4CAF50),
      ),
      OnboardingStep(
        title: l10n.get('security_agreement'),
        description: l10n.get('read_nda_terms'),
        icon: Icons.security_outlined,
        color: const Color(0xFF2196F3),
      ),
      OnboardingStep(
        title: l10n.get('id_verification'),
        description: l10n.get('take_id_photos'),
        icon: Icons.verified_user_outlined,
        color: const Color(0xFF9C27B0),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();

    ref.read(employeeProvider.notifier).getAll();
    ref.read(visitTypeProvider.notifier).getAll();
  }

  void _startRegistration() {
    context.go('/visitor');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = _getSteps(l10n);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _startRegistration,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              l10n.get('get_started'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: const [
          LanguageSelector(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primary,
                      AppTheme.primary.withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.network(
                      'https://xsnvhpjzdpwgmfhjroii.supabase.co/storage/v1/object/public/images//logo.PNG',
                      height: 40,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.get('welcome'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.get('complete_registration_steps'),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Step cards
              ...steps.asMap().entries.map((entry) {
                final index = entry.key;
                final step = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        // Step number
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: step.color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: step.color,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 20),

                        // Step content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                step.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              // Bottom button
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  OnboardingStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}
