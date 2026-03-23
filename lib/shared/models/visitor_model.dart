import 'dart:typed_data';

import 'package:employee_checkpoint/core/models/visit_type.dart';
import 'package:employee_checkpoint/shared/models/employee.dart';

class VisitorModel {
  String? id;
  String name;
  String email;
  String company;
  String? documentUrl1;
  String? documentUrl2;
  String? signatureImage;
  VisitType? visitType;
  Uint8List? frontIdPhotoFile;
  Uint8List? backIdPhotoFile;
  Uint8List? signatureFile;
  EmployeeModel? employee;
  String? ndaId;
  String? documentNumber;
  String? country;
  String? documentType;

  VisitorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.company,
    this.documentUrl1,
    this.documentUrl2,
    this.signatureImage,
    this.visitType,
    this.frontIdPhotoFile,
    this.backIdPhotoFile,
    this.signatureFile,
    this.employee,
    this.ndaId,
    this.documentNumber,
    this.country,
    this.documentType,
  });

  factory VisitorModel.fromJson(Map<String, dynamic> json) {
    return VisitorModel(
      id: json['id'] as String?,
      name: json['name'] as String,
      email: json['email'] as String,
      company: json['company'] as String,
    );
  }

  factory VisitorModel.fromJsonCreate(Map<String, dynamic> json) {
    return VisitorModel(
      id: json['id'] as String?,
      name: json['name'] as String,
      email: json['email'] as String,
      company: json['company'] as String,
      documentUrl1: json['documentUrl1'] as String?,
      documentUrl2: json['documentUrl2'] as String?,
      signatureImage: json['signatureImage'] as String?,
      visitType: json['visitType'],
      frontIdPhotoFile: json['frontIdPhotoFile'] as Uint8List?,
      backIdPhotoFile: json['backIdPhotoFile'] as Uint8List?,
      signatureFile: json['signatureFile'] as Uint8List?,
      employee: json['employee'],
      documentNumber: json['documentNumber'] as String?,
      country: json['country'] as String?,
      documentType: json['documentType'] as String?,
      ndaId: json['ndaId'] as String? ?? '',
    );
  }

  factory VisitorModel.fromJsonNDA(Map<String, dynamic> json) {
    return VisitorModel(
      id: null,
      name: json['name'],
      email: json['email'],
      company: json['company'],
      visitType: json['visitType'],
      documentType: json['documentType'],
      documentNumber: json['documentNumber'],
      employee: json['employee'],
      country: json['country'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'company': company,
      'documentUrl1': documentUrl1,
      'documentUrl2': documentUrl2,
      'signatureImage': signatureImage,
      'visitTypeId': visitType!.id,
      'employeeId': employee!.id,
      'documentNumber': documentNumber,
      'countryOfOrigin': country,
      'documentType': documentType,
      'ndaId': ndaId,
    };
  }

  Map<String, dynamic> toJsonNDA() {
    return {
      'name': name,
      'email': email,
      'company': company,
      'visitTypeId': visitType!.id,
      'documentType': documentType,
      'documentNumber': documentNumber,
      'employeeId': employee!.id,
      'countryOfOrigin': country,
    };
  }

  VisitorModel copyWith({
    String? name,
    String? email,
    String? company,
    String? documentUrl1,
    String? documentUrl2,
    String? signatureImage,
    VisitType? visitType,
    Uint8List? frontIdPhotoFile,
    Uint8List? backIdPhotoFile,
    Uint8List? signatureFile,
    EmployeeModel? employee,
    String? id,
    String? documentNumber,
    String? country,
    String? documentType,
    String? ndaId,
  }) {
    return VisitorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      company: company ?? this.company,
      documentUrl1: documentUrl1 ?? this.documentUrl1,
      documentUrl2: documentUrl2 ?? this.documentUrl2,
      signatureImage: signatureImage ?? this.signatureImage,
      visitType: visitType ?? this.visitType,
      frontIdPhotoFile: frontIdPhotoFile ?? this.frontIdPhotoFile,
      backIdPhotoFile: backIdPhotoFile ?? this.backIdPhotoFile,
      signatureFile: signatureFile ?? this.signatureFile,
      employee: employee ?? this.employee,
      documentNumber: documentNumber ?? this.documentNumber,
      country: country ?? this.country,
      documentType: documentType ?? this.documentType,
      ndaId: ndaId ?? this.ndaId,
    );
  }
}
