import 'package:employee_checkpoint/core/models/custom_response.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';
import 'package:employee_checkpoint/shared/models/employee_punch.dart';

abstract class IEmployeeRepository {
  Future<EmployeeModel?> getEmployeeById(String employeeId);
  Future<List<EmployeeLogs>> getEmployeeLogs(EmployeeModel employee);
  Future<CustomResponse<void>> logEntry({
    required String employeeId,
    required String logType, // 'IN' or 'OUT'
  });
  Future<CustomResponse<void>> handleBreak({
    required String employeeId,
    String? details,
  });
  Future<EmployeeStatus> getCurrentStatus(String employeeId);
}
