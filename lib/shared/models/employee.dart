// employee_model.dart
class EmployeeModel {
  final String id;
  final String name;
  final String? email;
  final String? position;
  final String? department;
  bool? hasVisitors = false;

  EmployeeModel({
    required this.id,
    required this.name,
    this.email,
    this.position,
    this.department,
    this.hasVisitors,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      position: json['position'],
      department: json['department'],
      hasVisitors: json['hasVisitors'] ?? false,
    );
  }
}

// status_model.dart
class EmployeeStatus {
  final EmployeeModel employee;
  final TodayActivity todayActivity;
  final String status; // 'NOT_CLOCKED_IN', 'WORKING', 'ON_BREAK', 'CLOCKED_OUT'

  EmployeeStatus({
    required this.employee,
    required this.todayActivity,
    required this.status,
  });

  factory EmployeeStatus.fromJson(Map<String, dynamic> json) {
    return EmployeeStatus(
      employee: EmployeeModel.fromJson(json['employee']),
      todayActivity: TodayActivity.fromJson(json['todayActivity']),
      status: json['status'],
    );
  }
}

class TodayActivity {
  final DateTime? clockIn;
  final DateTime? clockOut;
  final Break? activeBreak;
  final Break? lastBreak;

  TodayActivity({
    this.clockIn,
    this.clockOut,
    this.activeBreak,
    this.lastBreak,
  });

  factory TodayActivity.fromJson(Map<String, dynamic> json) {
    return TodayActivity(
      clockIn: json['clockIn'] != null ? DateTime.parse(json['clockIn']) : null,
      clockOut:
          json['clockOut'] != null ? DateTime.parse(json['clockOut']) : null,
      activeBreak: json['activeBreak'] != null
          ? Break.fromJson(json['activeBreak'])
          : null,
      lastBreak:
          json['lastBreak'] != null ? Break.fromJson(json['lastBreak']) : null,
    );
  }
}

class Break {
  final DateTime startTime;
  final DateTime? endTime;
  final int duration; // in minutes

  Break({
    required this.startTime,
    this.endTime,
    required this.duration,
  });

  factory Break.fromJson(Map<String, dynamic> json) {
    return Break(
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      duration: json['duration'],
    );
  }
}
