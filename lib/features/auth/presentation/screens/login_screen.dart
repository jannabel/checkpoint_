// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:employee_checkpoint/features/employee/presentation/providers/employee_repository_provider.dart';
// import 'package:employee_checkpoint/core/theme/app_theme.dart';
// import 'package:employee_checkpoint/core/localization/app_localizations.dart';

// class LoginScreen extends ConsumerStatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   ConsumerState<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends ConsumerState<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _codeController = TextEditingController();
//   bool _isLoading = false;

//   Future<void> _handleLogin() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     try {
//       final repository = ref.read(employeeRepositoryProvider);
//       final employee = await repository.getEmployeeByCode(_codeController.text);

//       if (employee == null) {
//         if (mounted) {
//           final l10n = AppLocalizations.of(context);
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(l10n.get('invalid_employee_code')),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//         return;
//       }

//       if (mounted) {
//         if (employee.isAdmin) {
//           context.go('/admin/scan', extra: employee);
//         } else {
//           context.go('/employee/pass/${employee.code}', extra: employee);
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _codeController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final l10n = AppLocalizations.of(context);

//     return Scaffold(
//       backgroundColor: AppTheme.primaryWhite,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   // Logo
//                   Container(
//                     padding: const EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       color: AppTheme.primary,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppTheme.primary.withValues(alpha: 0.1),
//                           blurRadius: 20,
//                           offset: const Offset(0, 10),
//                         ),
//                       ],
//                     ),
//                     child: const Icon(
//                       Icons.work,
//                       size: 80,
//                       color: AppTheme.primaryWhite,
//                     ),
//                   ),
//                   const SizedBox(height: 32),
//                   // Title
//                   Text(
//                     l10n.get('app_title'),
//                     textAlign: TextAlign.center,
//                     style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                           color: AppTheme.primary,
//                           fontWeight: FontWeight.bold,
//                         ),
//                   ),
//                   const SizedBox(height: 48),
//                   // Employee Code Input
//                   TextFormField(
//                     controller: _codeController,
//                     decoration: InputDecoration(
//                       labelText: l10n.get('employee_code'),
//                       hintText: l10n.get('enter_employee_code'),
//                       prefixIcon: const Icon(
//                         Icons.badge,
//                         color: AppTheme.textGray,
//                       ),
//                       filled: true,
//                       fillColor: AppTheme.secondaryGray,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: AppTheme.primary,
//                           width: 2,
//                         ),
//                       ),
//                       errorBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: Colors.red,
//                         ),
//                       ),
//                       focusedErrorBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(
//                           color: Colors.red,
//                           width: 2,
//                         ),
//                       ),
//                     ),
//                     textCapitalization: TextCapitalization.characters,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return l10n.get('please_enter_employee_code');
//                       }
//                       if (!RegExp(r'^EMP-\d{4}$').hasMatch(value)) {
//                         return l10n.get('invalid_employee_code_format');
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 24),
//                   // Login Button
//                   FilledButton(
//                     onPressed: _isLoading ? null : _handleLogin,
//                     style: FilledButton.styleFrom(
//                       backgroundColor: AppTheme.primary,
//                       foregroundColor: AppTheme.primaryWhite,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       elevation: 0,
//                     ),
//                     child: _isLoading
//                         ? const SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(
//                                   AppTheme.primaryWhite),
//                             ),
//                           )
//                         : Text(
//                             l10n.get('login'),
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
