// To parse this JSON data, do
//
//     final paymentResponse = paymentResponseFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

PaymentResponse paymentResponseFromJson(String str) =>
    PaymentResponse.fromJson(json.decode(str));

String paymentResponseToJson(PaymentResponse data) =>
    json.encode(data.toJson());

class PaymentResponse {
  String? clientSecret;
  String? tripId;
  String? studentId;
  String? amount;
  String? date;

  PaymentResponse({
    this.clientSecret,
    this.tripId,
    this.studentId,
    this.amount,
    this.date,
  });

  factory PaymentResponse.fromJson(
          DocumentSnapshot<Map<String, dynamic>> json) =>
      PaymentResponse(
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
