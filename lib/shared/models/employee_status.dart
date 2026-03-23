import 'package:employee_checkpoint/shared/models/employee.dart';

class EmployeeStatus {
  final String status; // 'NOT_CLOCKED_IN', 'WORKING', 'ON_BREAK', 'CLOCKED_OUT'
  final EmployeeModel employee;

  EmployeeStatus({
    required this.status,
    required this.employee,
  });

  factory EmployeeStatus.fromJson(Map<String, dynamic> json) {
    return EmployeeStatus(
      status: json['status'] as String,
      employee: EmployeeModel.fromJson(json['employee']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      // 'employee': employee.toJson(),
    };
  }
}
