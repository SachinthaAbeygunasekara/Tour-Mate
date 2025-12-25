// To parse this JSON data, do
//
//     final allUsersData = allUsersDataFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

List<AllUsersData> allUsersDataFromJson(String str) => List<AllUsersData>.from(
    json.decode(str).map((x) => AllUsersData.fromJson(x)));

String allUsersDataToJson(List<AllUsersData> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllUsersData {
  String? id;
  String? email;
  String? userType;
  bool? status;
  String? requestStatus;
  String? token;
  AllUsersRegisterDetails? registerDetails;

  AllUsersData({
    this.id,
    this.email,
    this.userType,
    this.status,
    this.requestStatus,
    this.token,
    this.registerDetails,
  });

  factory AllUsersData.fromJson(
          QueryDocumentSnapshot<Map<String, dynamic>> json) =>
      AllUsersData(
        id: json["id"],
        email: json["email"],
        userType: json["userType"],
        status: json["status"],
        requestStatus: json["requestStatus"],
        token: json["token"],
        registerDetails: json["register-details"] == null
            ? null
            : AllUsersRegisterDetails.fromJson(json["register-details"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "email": email,
        "userType": userType,
        "status": status,
        "requestStatus": requestStatus,
        "token": token,
        "register-details": registerDetails?.toJson(),
      };
}

class AllUsersRegisterDetails {
  String? firstName;
  String? lastName;
  String? studentId;
  String? teacherId;
  String? grade;
  String? mobileNo;
  String? userImageUrl;

  AllUsersRegisterDetails({
    this.firstName,
    this.lastName,
    this.studentId,
    this.teacherId,
    this.grade,
    this.mobileNo,
    this.userImageUrl,
  });

  factory AllUsersRegisterDetails.fromJson(Map<String, dynamic> json) =>
      AllUsersRegisterDetails(
        firstName: json["firstName"],
        lastName: json["lastName"],
        studentId: json["studentId"],
        teacherId: json["teacherId"],
        grade: json["grade"],
        mobileNo: json["mobileNo"],
        userImageUrl: json["userImageUrl"],
      );

  Map<String, dynamic> toJson() => {
        "firstName": firstName,
        "lastName": lastName,
        "studentId": studentId,
        "teacherId": teacherId,
        "grade": grade,
        "mobileNo": mobileNo,
        "userImageUrl": userImageUrl,
      };
}
