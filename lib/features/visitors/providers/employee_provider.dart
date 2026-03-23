import 'package:employee_checkpoint/features/employee/data/repositories/employee_repository.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final employeeProvider =
    StateNotifierProvider<EmployeeNotifier, AsyncValue<List<EmployeeModel?>>>(
        (ref) {
  return EmployeeNotifier();
});

class EmployeeNotifier extends StateNotifier<AsyncValue<List<EmployeeModel?>>> {
  EmployeeNotifier() : super(const AsyncValue.loading()) {
    getAll();
  }
  final _employeeRepository = EmployeeRepository();

  getAll() async {
    var response = await _employeeRepository.getAllHostEmployees();
    state = AsyncValue.data(response);
  }
}
