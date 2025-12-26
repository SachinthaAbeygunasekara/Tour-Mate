// To parse this JSON data, do
//
//     final allPaymentResponse = allPaymentResponseFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

List<AllPaymentResponse> allPaymentResponseFromJson(String str) =>
    List<AllPaymentResponse>.from(
        json.decode(str).map((x) => AllPaymentResponse.fromJson(x)));

String allPaymentResponseToJson(List<AllPaymentResponse> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AllPaymentResponse {
  String? clientSecret;
  String? tripId;
  String? studentId;
  String? amount;
  String? date;

  AllPaymentResponse({
    this.clientSecret,
    this.tripId,
    this.studentId,
    this.amount,
    this.date,
  });

  factory AllPaymentResponse.fromJson(
          QueryDocumentSnapshot<Map<String, dynamic>> json) =>
      AllPaymentResponse(
        clientSecret: json["client_secret"],
        tripId: json["trip_id"],
        studentId: json["student_id"],
        amount: json["amount"],
        date: json["date"],
      );

  Map<String, dynamic> toJson() => {
        "client_secret": clientSecret,
        "trip_id": tripId,
        "student_id": studentId,
        "amount": amount,
        "date": date,
      };
}
