import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class InternshipApplicationModel {
  final String? applicationId;
  final String userId;
  final String internshipId;
  final String internshipName;
  final String categoryId;
  final String status;
  final Timestamp appliedAt;
  final Timestamp? acceptedAt;
  final Timestamp? internshipStartDate;
  final Timestamp? internshipEndDate;
  final String? resumeUrl;
  final String? resumePublicId;
  final String? paymentReceiptUrl;
  final String? paymentReceiptPublicId;
  final String name;
  final String fatherName;
  final String idCardNo;
  final String instituteName;
  final String? experience;
  final String? linkedInPortfolioUrl;
  final String? expectation;
  final String? phoneNumber;

  InternshipApplicationModel({
    this.applicationId, required this.userId, required this.internshipId,
    required this.internshipName, required this.categoryId, required this.status,
    required this.appliedAt, this.acceptedAt, this.internshipStartDate,
    this.internshipEndDate, this.resumeUrl, this.resumePublicId,
    this.paymentReceiptUrl, this.paymentReceiptPublicId, required this.name,
    required this.fatherName, required this.idCardNo, required this.instituteName,
    this.experience, this.linkedInPortfolioUrl, this.expectation, this.phoneNumber,
  });

  InternshipApplicationModel copyWith({
    String? status,
    ValueGetter<Timestamp?>? acceptedAt,
    ValueGetter<Timestamp?>? internshipStartDate,
    ValueGetter<Timestamp?>? internshipEndDate,
  }) {
    return InternshipApplicationModel(
      applicationId: applicationId, userId: userId, internshipId: internshipId,
      internshipName: internshipName, categoryId: categoryId,
      status: status ?? this.status, appliedAt: appliedAt,
      acceptedAt: acceptedAt != null ? acceptedAt() : this.acceptedAt,
      internshipStartDate: internshipStartDate != null ? internshipStartDate() : this.internshipStartDate,
      internshipEndDate: internshipEndDate != null ? internshipEndDate() : this.internshipEndDate,
      name: name, fatherName: fatherName, idCardNo: idCardNo, instituteName: instituteName,
      resumeUrl: resumeUrl, resumePublicId: resumePublicId, paymentReceiptUrl: paymentReceiptUrl,
      paymentReceiptPublicId: paymentReceiptPublicId, experience: experience,
      linkedInPortfolioUrl: linkedInPortfolioUrl, expectation: expectation, phoneNumber: phoneNumber,
    );
  }

  factory InternshipApplicationModel.fromJson(Map<String, dynamic> json) {
    return InternshipApplicationModel(
      applicationId: json["applicationId"], userId: json['userId'] ?? '',
      internshipId: json['internshipId'] ?? '', internshipName: json['internshipName'] ?? '',
      categoryId: json['categoryId'] ?? '', status: json['status'] ?? 'payment_pending',
      appliedAt: json['appliedAt'], acceptedAt: json['acceptedAt'],
      internshipStartDate: json['internshipStartDate'], internshipEndDate: json['internshipEndDate'],
      resumeUrl: json['resumeUrl'], resumePublicId: json['resumePublicId'],
      paymentReceiptUrl: json['paymentReceiptUrl'], paymentReceiptPublicId: json['paymentReceiptPublicId'],
      name: json['name'] ?? '', fatherName: json['fatherName'] ?? '',
      idCardNo: json['idCardNo'] ?? '', instituteName: json['instituteName'] ?? '',
      experience: json['experience'], linkedInPortfolioUrl: json['linkedInPortfolioUrl'],
      expectation: json['expectation'], phoneNumber: json['phoneNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "applicationId": applicationId, "userId": userId, "internshipId": internshipId,
      "internshipName": internshipName, "categoryId": categoryId, "status": status,
      "appliedAt": appliedAt, "acceptedAt": acceptedAt,
      "internshipStartDate": internshipStartDate, "internshipEndDate": internshipEndDate,
      "resumeUrl": resumeUrl, "resumePublicId": resumePublicId,
      "paymentReceiptUrl": paymentReceiptUrl, "paymentReceiptPublicId": paymentReceiptPublicId,
      "name": name, "fatherName": fatherName, "idCardNo": idCardNo, "instituteName": instituteName,
      "experience": experience, "linkedInPortfolioUrl": linkedInPortfolioUrl,
      "expectation": expectation, "phoneNumber": phoneNumber,
    };
  }
}