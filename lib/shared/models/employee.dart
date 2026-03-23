import 'package:employee_checkpoint/shared/models/employee_punch.dart';

class EmployeeModel {
  String id;
  String? code;
  DateTime? createdAt;
  String name;
  String? email;
  String? phone;
  String? department;
  String? position;
  String? address;
  DateTime? updatedAt;
  bool? hasVisitors;
  List<EmployeeLogs>? logs;

  EmployeeModel({
    required this.id,
    this.code,
    this.createdAt,
    required this.name,
    this.email,
    this.phone,
    this.department,
    this.position,
    this.address,
    this.updatedAt,
    this.logs,
    this.hasVisitors,
  });

  EmployeeModel copyWith({
    String? id,
    DateTime? createdAt,
    String? name,
    String? code,
    String? email,
    String? phone,
    String? department,
    dynamic position,
    dynamic address,
    DateTime? updatedAt,
    bool? hasVisitors,
    List<EmployeeLogs>? logs,
  }) =>
      EmployeeModel(
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        department: department ?? this.department,
        position: position ?? this.position,
        address: address ?? this.address,
        updatedAt: updatedAt ?? this.updatedAt,
        hasVisitors: hasVisitors ?? this.hasVisitors,
        logs: logs ?? this.logs,
      );

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
        id: json["id"],
        createdAt: json["createdAt"] != null
            ? DateTime.parse(json["createdAt"])
            : null,
        name: json["name"],
        email: json["email"],
        phone: json["phone"],
        department: json["department"],
        position: json["position"],
        address: json["address"],
        updatedAt: json["updatedAt"] != null
            ? DateTime.parse(json["updatedAt"])
            : null,
        hasVisitors: json["hasVisitors"],
        code: json["code"],
        logs: json["logs"] != null
            ? (json["logs"] as List)
                .map((log) => EmployeeLogs.fromJson(log))
                .toList()
            : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "createdAt": createdAt?.toIso8601String(),
        "name": name,
        "email": email,
        "phone": phone,
        "department": department,
        "position": position,
        "address": address,
        "updatedAt": updatedAt?.toIso8601String(),
        "hasVisitors": hasVisitors,
        "code": code,
        "logs": logs?.map((log) => log.toJson()).toList(),
      };
}
