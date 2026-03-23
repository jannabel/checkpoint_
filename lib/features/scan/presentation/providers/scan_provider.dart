import 'dart:convert';

import 'package:employee_checkpoint/core/models/api_error.dart';
import 'package:employee_checkpoint/features/employee/presentation/providers/employee_repository_provider.dart';
import 'package:employee_checkpoint/features/employee/presentation/screens/employee_action_screen.dart';
import 'package:employee_checkpoint/shared/models/employee_punch.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Cache for employee data and recent punches
class ScanCache {
  static final Map<String, EmployeeModel> _employeeCache = {};
  static final Map<String, List<EmployeeLogs>> _punchesCache = {};
  static final Map<String, DateTime> _cacheTimestamps = {};

  static const Duration _cacheExpiry = Duration(minutes: 5);

  static void cacheEmployee(EmployeeModel employee) {
    _employeeCache[employee.id] = employee;
    _cacheTimestamps[employee.id] = DateTime.now();
  }

  static EmployeeModel? getCachedEmployee(String id) {
    final timestamp = _cacheTimestamps[id];
    if (timestamp == null ||
        DateTime.now().difference(timestamp) > _cacheExpiry) {
      _employeeCache.remove(id);
      _cacheTimestamps.remove(id);
      return null;
    }
    return _employeeCache[id];
  }

  static void cachePunches(String employeeId, List<EmployeeLogs> punches) {
    _punchesCache[employeeId] = punches;
  }

  static List<EmployeeLogs>? getCachedPunches(String employeeId) {
    return _punchesCache[employeeId];
  }

  static void clearCache() {
    _employeeCache.clear();
    _punchesCache.clear();
    _cacheTimestamps.clear();
  }
}

String sanitizeJson(String input) {
  return input
      .replaceAll('“', '"')
      .replaceAll('”', '"')
      .replaceAll('‘', "'")
      .replaceAll('’', "'");
}

class ScanNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  ScanNotifier(this.ref) : super(const AsyncValue.data(null));

  // Preload employee data for better performance
  Future<void> preloadEmployeeData(List<String> employeeIds) async {
    try {
      final repository = ref.read(employeeRepositoryProvider);

      // Preload employees in parallel
      final futures = employeeIds.map((id) async {
        if (ScanCache.getCachedEmployee(id) == null) {
          final employee = await repository.getEmployeeById(id);
          if (employee != null) {
            ScanCache.cacheEmployee(employee);
            // Also preload recent punches
            final punches = await repository.getEmployeeLogs(employee);
            ScanCache.cachePunches(id, punches);
          }
        }
      });

      await Future.wait(futures);
    } catch (e) {
      // Silently fail preloading - it's just for performance optimization
      print('Preload failed: $e');
    }
  }

  Future<ScanResult> handleScan(String json, BuildContext context) async {
    print('scan called with json: $json');
    final l10n = AppLocalizations.of(context);

    state = const AsyncValue.loading();

    final qrData = sanitizeJson(json);
    final repository = ref.read(employeeRepositoryProvider);

    //validate if the qrdata is valid json
    var decode;
    try {
      decode = jsonDecode(qrData);
    } catch (e) {
      state = const AsyncValue.data(null);
      return ScanResult(
        message: l10n.get('invalid_employee_code'),
        subtitle: l10n.get('invalid_employee_code'),
        employeeName: '',
        icon: Icons.error,
        color: Colors.red,
      );
    }

    // Parse employee ID from QR data
    final employeeData = decode;
    final token = employeeData?['token'];
    print('Parsed token: $token');
    final userType = employeeData?['userType'] as int?;

    if (token == null) {
      state = const AsyncValue.data(null);
      return ScanResult(
        message: l10n.get('invalid_employee_code'),
        subtitle: l10n.get('invalid_employee_code'),
        employeeName: '',
        icon: Icons.error,
        color: Colors.red,
      );
    }

    if (userType == 1) {
      // TODO: Handle visitor
      state = const AsyncValue.data(null);
      return const ScanResult(
        message: 'Visitor QR detected',
        subtitle: 'Visitor functionality not implemented',
        employeeName: '',
        icon: Icons.info,
        color: Colors.blue,
      );
    }

    try {
      // Get current status from API
      final status = await repository.getCurrentStatus(token);
      final employee = status.employee;

      print('Employee: ${employee.name}');
      print('Current status: ${status.status}');

      ScanResult result;

      switch (status.status) {
        case 'NOT_CLOCKED_IN':
          // First punch of the day - Clock In
          try {
            await repository.logEntry(
              employeeId: token,
              logType: 'IN',
            );

            result = ScanResult(
              message: l10n.get('welcome'),
              subtitle: l10n.get('you_have_checked_in'),
              employeeName: employee.name,
              icon: Icons.login,
              color: Colors.green,
            );
          } on Exception catch (e) {
            // Handle specific API errors like "Already have a IN log for today"
            result = ScanResult(
              message: l10n.get('check_in_error'),
              subtitle: e.toString(),
              employeeName: employee.name,
              icon: Icons.error,
              color: Colors.red,
            );
          }
          break;

        case 'WORKING':
          // Show dialog to choose between break or checkout
          final shouldTakeBreak =
              await _showBreakOrCheckoutDialog(context, employee);

          if (shouldTakeBreak == null) {
            // User dismissed the dialog
            state = const AsyncValue.data(null);
            return ScanResult(
              message: 'Acción cancelada',
              subtitle: 'No se realizó ningún registro',
              employeeName: employee.name,
              icon: Icons.cancel,
              color: Colors.grey,
            );
          }

          if (shouldTakeBreak) {
            // Start break
            try {
              await repository.handleBreak(
                employeeId: token,
                details: 'Break iniciado',
              );

              result = ScanResult(
                message: l10n.get('break_time'),
                subtitle: l10n.get('enjoy_your_break'),
                employeeName: employee.name,
                icon: Icons.coffee,
                color: Colors.orange,
              );
            } on Exception catch (e) {
              result = ScanResult(
                message: l10n.get('break_start_error'),
                subtitle: e.toString(),
                employeeName: employee.name,
                icon: Icons.error,
                color: Colors.red,
              );
            }
          } else {
            // Clock out
            try {
              await repository.logEntry(
                employeeId: token,
                logType: 'OUT',
              );

              result = ScanResult(
                message: l10n.get('goodbye'),
                subtitle: l10n.get('you_have_checked_out'),
                employeeName: employee.name,
                icon: Icons.logout,
                color: Colors.blue,
              );
            } on Exception catch (e) {
              result = ScanResult(
                message: l10n.get('check_out_error'),
                subtitle: e.toString(),
                employeeName: employee.name,
                icon: Icons.error,
                color: Colors.red,
              );
            }
          }
          break;

        case 'ON_BREAK':
          // End break

          var response = await repository.handleBreak(
            employeeId: token,
            details: 'Break finalizado',
          );

          if (response.success!) {
            result = ScanResult(
              message: l10n.get('working_again'),
              subtitle: l10n.get('you_have_resumed_work'),
              employeeName: employee.name,
              icon: Icons.work,
              color: Colors.green,
            );
          } else {
            result = ScanResult(
              message: response.message ?? '',
              subtitle: response.message ?? '',
              employeeName: employee.name,
              icon: Icons.error,
              color: Colors.red,
            );
          }

          break;

        case 'CLOCKED_OUT':
          // Already clocked out, can clock in again

          var response = await repository.logEntry(
            employeeId: token,
            logType: 'IN',
          );

          if (response.success!) {
            result = ScanResult(
              message: l10n.get('welcome_back'),
              subtitle: l10n.get('you_have_checked_in'),
              employeeName: employee.name,
              icon: Icons.login,
              color: Colors.green,
            );
          } else {
            result = ScanResult(
              message: response.message ?? '',
              subtitle: response.message ?? '',
              employeeName: employee.name,
              icon: Icons.error,
              color: Colors.red,
            );
          }

          break;

        default:
          result = ScanResult(
            message: 'Estado desconocido',
            subtitle: 'Estado: ${status.status}',
            employeeName: employee.name,
            icon: Icons.error,
            color: Colors.red,
          );
      }

      state = const AsyncValue.data(null);
      return result;
    } on Exception catch (apiError) {
      print('API Error in handleScan: ${apiError.toString()}');
      state = const AsyncValue.data(null);
      return ScanResult(
        message: l10n.get('server_error'),
        subtitle: apiError.toString(),
        employeeName: '',
        icon: Icons.error,
        color: Colors.red,
      );
    } catch (e) {
      print('Error in handleScan: $e');
      state = const AsyncValue.data(null);
      return ScanResult(
        message: l10n.get('employee_not_found'),
        subtitle: 'Error: $e',
        employeeName: '',
        icon: Icons.error,
        color: Colors.red,
      );
    }
  }
}

Future<bool?> _showBreakOrCheckoutDialog(
    BuildContext context, EmployeeModel employee) async {
  final l10n = AppLocalizations.of(context);

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => EmployeeActionScreen(
      employeeName: employee.name,
      l10n: l10n,
    ),
  );

  // If the dialog returns null, it means it was dismissed
  // or the user closed it without making a choice.
  // You can handle this case as needed.

  if (result == null) {
    // Modal was already closed, just return null
    return null;
  }

  return result;
}

final scanProvider =
    StateNotifierProvider<ScanNotifier, AsyncValue<void>>((ref) {
  return ScanNotifier(ref);
});

class ScanResult {
  final String message;
  final String subtitle;
  final String employeeName;
  final IconData icon;
  final Color color;

  const ScanResult({
    required this.message,
    required this.subtitle,
    required this.employeeName,
    required this.icon,
    required this.color,
  });
}

class BreakOrCheckoutScreen extends StatelessWidget {
  final String employeeName;
  final AppLocalizations l10n;

  const BreakOrCheckoutScreen({
    super.key,
    required this.employeeName,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                employeeName.isNotEmpty ? employeeName : 'Employee',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.black87,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Divider(
                color: Colors.grey.shade300,
                thickness: 1.2,
                height: 32,
              ),
              const SizedBox(height: 24),
              _DashboardActionButton(
                icon: Icons.coffee,
                iconColor: const Color(0xFFFFA726),
                title: l10n.get('break').toUpperCase(),
                subtitle: 'Take a break',
                onTap: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 32),
              _DashboardActionButton(
                icon: Icons.logout,
                iconColor: const Color(0xFF1976D2),
                title: l10n.get('check_out').toUpperCase(),
                subtitle: 'End your shift',
                onTap: () => Navigator.of(context).pop(false),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardActionButton({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.all(14),
                child: Icon(
                  icon,
                  size: 36,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
