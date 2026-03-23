import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';

class EmployeeBottomNav extends StatelessWidget {
  final EmployeeModel employee;
  final int currentIndex;

  const EmployeeBottomNav({
    super.key,
    required this.employee,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go('/employee/pass/${employee.id}', extra: employee);
            break;
          case 1:
            context.go('/employee/breaks/${employee.id}', extra: employee);
            break;
          case 2:
            context.go('/employee/profile/${employee.id}', extra: employee);
            break;
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.credit_card),
          label: 'Pass',
        ),
        NavigationDestination(
          icon: Icon(Icons.coffee),
          label: 'Breaks',
        ),
        NavigationDestination(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
