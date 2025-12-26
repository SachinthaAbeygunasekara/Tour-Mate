// To parse this JSON data, do
//
//     final userRegisterData = userRegisterDataFromJson(jsonString);

import 'dart:convert';

UserRegisterData userRegisterDataFromJson(String str) => UserRegisterData.fromJson(json.decode(str));

String userRegisterDataToJson(UserRegisterData data) => json.encode(data.toJson());

class UserRegisterData {
  RegisterDetails? registerDetails;

  UserRegisterData({
    this.registerDetails,
  });

  factory UserRegisterData.fromJson(Map<String, dynamic> json) => UserRegisterData(
    registerDetails: json["register-details"] == null ? null : RegisterDetails.fromJson(json["register-details"]),
  );

  Map<String, dynamic> toJson() => {
    "register-details": registerDetails?.toJson(),
  };
}

class RegisterDetails {
  String? firstName;
  String? lastName;
  String? studentId;
  String? grade;
  String? mobileNo;
  String? city;
  String? emergencyPersonName;
  String? emergencyMobileNo;
  String? userImageUrl;
  String? teacherId;

  RegisterDetails({
    this.firstName,
    this.lastName,
    this.studentId,
    this.grade,
    this.mobileNo,
    this.city,
    this.emergencyPersonName,
    this.emergencyMobileNo,
    this.userImageUrl,
    this.teacherId,
  });

  factory RegisterDetails.fromJson(Map<String, dynamic> json) => RegisterDetails(
    firstName: json["firstName"],
    lastName: json["lastName"],
    studentId: json["studentId"],
    grade: json["grade"],
    mobileNo: json["mobileNo"],
    city: json["city"],
    emergencyPersonName: json["emergencyPersonName"],
    emergencyMobileNo: json["emergencyMobileNo"],
    userImageUrl: json["userImageUrl"],
    teacherId: json["teacherId"],
  );

  Map<String, dynamic> toJson() => {
    "firstName": firstName,
    "lastName": lastName,
    "studentId": studentId,
    "grade": grade,
    "mobileNo": mobileNo,
    "city": city,
    "emergencyPersonName": emergencyPersonName,
    "emergencyMobileNo": emergencyMobileNo,
    "userImageUrl": userImageUrl,
    "teacherId": teacherId,
  };
}
