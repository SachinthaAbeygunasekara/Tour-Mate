// To parse this JSON data, do
//
//     final allTeachersListData = allTeachersListDataFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

List<AllTeachersListData> allTeachersListDataFromJson(String str) =>
    List<AllTeachersListData>.from(
        json.decode(str).map((x) => AllTeachersListData.fromJson(x)));

String allTeachersListDataToJson(List<AllTeachersListData> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllTeachersListData {
  String? id;
  String? token;
  bool? status;
  String? requestStatus;
  RegisterDetails? registerDetails;

  AllTeachersListData({
    this.id,
    this.status,
    this.token,
    this.requestStatus,
    this.registerDetails,
  });

  factory AllTeachersListData.fromJson(
          QueryDocumentSnapshot<Map<String, dynamic>> json) =>
      AllTeachersListData(
        id: json["id"],
        status: json["status"],
        token: json["token"],
        requestStatus: json["requestStatus"],
        registerDetails: json["register-details"] == null
            ? null
            : RegisterDetails.fromJson(json["register-details"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "token": token,
        "status": status,
        "requestStatus": requestStatus,
        "register-details": registerDetails?.toJson(),
      };
}

class RegisterDetails {
  String? firstName;
  String? lastName;
  String? userImageUrl;

  RegisterDetails({
    this.firstName,
    this.lastName,
    this.userImageUrl,
  });

  factory RegisterDetails.fromJson(Map<String, dynamic> json) =>
      RegisterDetails(
        firstName: json["firstName"],
        lastName: json["lastName"],
        userImageUrl: json["userImageUrl"],
      );

  Map<String, dynamic> toJson() => {
        "firstName": firstName,
        "lastName": lastName,
        "userImageUrl": userImageUrl,
      };
}
