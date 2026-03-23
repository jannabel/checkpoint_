import 'package:employee_checkpoint/features/employee/data/repositories/employee_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_checkpoint/features/employee/data/repositories/supabase_employee_repository.dart';
import 'package:employee_checkpoint/features/employee/domain/repositories/employee_repository.dart';

final employeeRepositoryProvider = Provider<IEmployeeRepository>((ref) {
  return EmployeeRepository();
});
