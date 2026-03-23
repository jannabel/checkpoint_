import 'dart:convert';

VisitType visitTypeFromJson(String str) => VisitType.fromJson(json.decode(str));

String visitTypeToJson(VisitType data) => json.encode(data.toJson());

class VisitType {
  String id;
  DateTime createdAt;
  String name;
  String description;
  bool isActive;
  DateTime updatedAt;

  VisitType({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.description,
    required this.isActive,
    required this.updatedAt,
  });

  VisitType copyWith({
    String? id,
    DateTime? createdAt,
    String? name,
    String? description,
    bool? isActive,
    DateTime? updatedAt,
  }) =>
      VisitType(
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        name: name ?? this.name,
        description: description ?? this.description,
        isActive: isActive ?? this.isActive,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  factory VisitType.fromJson(Map<String, dynamic> json) => VisitType(
        id: json["id"],
        createdAt: DateTime.parse(json["createdAt"]),
        name: json["name"],
        description: json["description"],
        isActive: json["isActive"],
        updatedAt: DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "createdAt": createdAt.toIso8601String(),
        "name": name,
        "description": description,
        "isActive": isActive,
        "updatedAt": updatedAt.toIso8601String(),
      };
}
