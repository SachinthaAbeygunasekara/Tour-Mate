// To parse this JSON data, do
//
//     final allStudentData = allStudentDataFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

AllStudentData allStudentDataFromJson(String str) =>
    AllStudentData.fromJson(json.decode(str));

String allStudentDataToJson(AllStudentData data) => json.encode(data.toJson());

class AllStudentData {
  String? id;
  String? email;
  String? connectionCode;
  String? userType;
  String? requestStatus;
  List<String>? connections;
  RegisterDetails? registerDetails;

  AllStudentData({
    this.id,
    this.email,
    this.connectionCode,
    this.connections,
    this.requestStatus,
    this.userType,
    this.registerDetails,
  });

  factory AllStudentData.fromJson(
          DocumentSnapshot<Map<String, dynamic>> json) =>
      AllStudentData(
        email: json["email"],
        requestStatus: json["requestStatus"],
        id: json["id"],
        connectionCode: json["connectionCode"],
        userType: json["userType"],
        registerDetails: json["register-details"] == null
            ? null
            : RegisterDetails.fromJson(json["register-details"]),
        connections: json["connections"] == null
            ? []
            : List<String>.from(json["connections"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "connectionCode": connectionCode,
        "userType": userType,
        "register-details": registerDetails?.toJson(),
        "connections": connections == null
            ? []
            : List<dynamic>.from(connections!.map((x) => x)),
      };

  DocumentReference get fireStoreRef =>
      FirebaseFirestore.instance.collection('users').doc("$id");

  Future<void> updateInfo() async {
    await fireStoreRef.update(toJson());
  }

  factory AllStudentData.fromJsonAppShared(Map<String, dynamic> json) =>
      AllStudentData(
        email: json["email"],
        requestStatus: json["requestStatus"],
        id: json["id"],
        connectionCode: json["connectionCode"],
        userType: json["userType"],
        registerDetails: json["register-details"] == null
            ? null
            : RegisterDetails.fromJson(json["register-details"]),
        connections: json["connections"] == null
            ? []
            : List<String>.from(json["connections"]!.map((x) => x)),
      );

  Map<String, dynamic> toJsonAppShared() => {
        "email": email,
        "requestStatus": requestStatus,
        "id": id,
        "connectionCode": connectionCode,
        "userType": userType,
        "register-details": registerDetails?.toJson(),
        "connections": connections == null
            ? []
            : List<dynamic>.from(connections!.map((x) => x)),
      };
}

class RegisterDetails {
  String? firstName;
  String? lastName;
  String? studentId;
  String? teacherId;
  String? grade;
  String? mobileNo;
  String? userImageUrl;

  RegisterDetails({
    this.firstName,
    this.lastName,
    this.studentId,
    this.teacherId,
    this.grade,
    this.mobileNo,
    this.userImageUrl,
  });

  factory RegisterDetails.fromJson(Map<String, dynamic> json) =>
      RegisterDetails(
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
