import 'package:employee_checkpoint/core/models/custom_response.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:employee_checkpoint/shared/models/employee_punch.dart';

abstract class IEmployeeRepository {
  Future<EmployeeModel?> getEmployeeById(String employeeId);
  Future<List<EmployeeLogs>> getEmployeeLogs(EmployeeModel employee);
  Future<CustomResponse<EmployeeModel>> logEntry(
      {required EmployeeLogs punch, required String token});
}
