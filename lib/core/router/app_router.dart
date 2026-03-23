import 'package:employee_checkpoint/features/home/home_screen.dart';
import 'package:employee_checkpoint/features/visitors/visitor_qr.dart';
import 'package:employee_checkpoint/features/visitors/visitor_screen.dart';
import 'package:employee_checkpoint/features/visitors/visitor_onboarding_screen.dart';
import 'package:employee_checkpoint/features/employee/presentation/screens/employee_action_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:employee_checkpoint/features/scan/presentation/screens/scan_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/scan',
  routes: [
    // GoRoute(
    //   path: '/scan',
    //   name: 'home',
    //   builder: (context, state) => const HomeScr{"id":"1"}
    // een(),
    // ),
    // GoRoute(
    //   path: '/employee/actions',
    //   name: 'employee-actions',
    //   builder: (context, state) => const EmployeeActionScreen(),
    // ),
    GoRoute(
      path: '/scan',
      name: 'scan',
      builder: (context, state) => const ScanScreen(),
    ),

    // GoRoute(
    //   path: '/login',
    //   builder: (context, state) => const LoginScreen(),
    // ),

    // Admin Shell Route
    // ShellRoute(
    //   builder: (context, state, child) => ScaffoldWithNavBar(child: child),
    //   routes: [
    //     GoRoute(
    //       path: '/admin/scan',
    //       builder: (context, state) => const ScanScreen(),
    //     ),
    //     // GoRoute(
    //     //   path: '/admin/employees',
    //     //   builder: (context, state) => const EmployeeBreakScreen(),
    //     // ),
    //   ],
    // )
    // Employee Shell Route
    // ShellRoute(
    //   builder: (context, state, child) {
    //     final employee = state.extra as Employee;
    //     int currentIndex = 0;
    //     final path = state.uri.path;
    //     if (path.contains('/employee/breaks/')) {
    //       currentIndex = 1;
    //     } else if (path.contains('/employee/profile/')) {
    //       currentIndex = 2;
    //     }
    //     return EmployeeShell(
    //       employee: employee,
    //       currentIndex: currentIndex,
    //       child: child,
    //     );
    //   },
    //   routes: [
    //     GoRoute(
    //       path: '/employee/pass/:code',
    //       builder: (context, state) {
    //         final employee = state.extra as EmployeeModel;
    //         return EmployeeBoardingPassScreen(employee: employee);
    //       },
    //     ),
    //     // GoRoute(
    //     //   path: '/employee/breaks/:code',
    //     //   builder: (context, state) {
    //     //     final employee = state.extra as Employee;
    //     //     return const EmployeeBreakScreen();
    //     //   },
    //     // ),
    //     // GoRoute(
    //     //   path: '/employee/profile/:code',
    //     //   builder: (context, state) {
    //     //     final employee = state.extra as Employee;
    //     //     return EmployeeDetailsScreen(employee: employee);
    //     //   },
    //     // ),
    //   ],
    // ),
  ],
);

var visitorsRoute = GoRouter(routes: [
  GoRoute(
    path: '/',
    builder: (context, state) => const VisitorOnboardingScreen(),
  ),
  GoRoute(
    path: '/visitor',
    builder: (context, state) {
      return const VisitorScreen();
    },
  ),
  GoRoute(
    path: '/visitor/qr',
    builder: (context, state) {
      final token = state.extra as String;
      return VisitorQR(token: token);
    },
  ),
]);
