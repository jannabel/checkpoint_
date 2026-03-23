import 'package:employee_checkpoint/shared/models/employee.dart';

class EmployeeLogs {
  String? token; //TODO: THIS SHOULD BE IN THE HEADER
  LogType logType;
  EmployeeModel? employee;

  EmployeeLogs({
    this.token,
    required this.logType,
    this.employee,
  });

  Map<String, dynamic> toJson() => {
        // 'token': token,
        // 'employee': employee?.id,
        'logType': logType.value,
      };

  factory EmployeeLogs.fromJson(Map<String, dynamic> json) => EmployeeLogs(
        // token: json['token'] as String?,
        logType: LogType.values.firstWhere(
          (e) => e.value == json['LogType'],
          orElse: () => LogType.in_,
        ),
        employee: json['employee'] != null
            ? EmployeeModel.fromJson(json['employee'])
            : null,
      );
}

enum LogType {
  in_('IN'),
  out('OUT'),
  break_('BREAK');

  final String value;
  const LogType(this.value);

  String get displayName {
    switch (this) {
      case LogType.in_:
        return 'Check In';
      case LogType.out:
        return 'Check Out';
      case LogType.break_:
        return 'Break';
    }
  }
}
