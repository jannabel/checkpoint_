import 'package:employee_checkpoint/shared/models/employee.dart';

class EmployeeLogs {
  String? id;
  String? token; //TODO: THIS SHOULD BE IN THE HEADER
  LogType logType;
  EmployeeModel? employee;
  DateTime? createdAt;
  DateTime? updatedAt;

  EmployeeLogs({
    this.id,
    this.token,
    required this.logType,
    this.employee,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        // 'token': token,
        // 'employee': employee?.id,
        'logType': logType.value,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory EmployeeLogs.fromJson(Map<String, dynamic> json) => EmployeeLogs(
        id: json['id'] as String?,
        // token: json['token'] as String?,
        logType: LogType.values.firstWhere(
          (e) => e.value == json['LogType'],
          orElse: () => LogType.in_,
        ),
        employee: json['employee'] != null
            ? EmployeeModel.fromJson(json['employee'])
            : null,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'])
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
