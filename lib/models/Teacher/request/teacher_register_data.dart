// // To parse this JSON data, do
// //
// //     final teacherRegisterRequest = teacherRegisterRequestFromJson(jsonString);
//
// import 'dart:convert';
//
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// TeacherRegisterRequest teacherRegisterRequestFromJson(String str) =>
//     TeacherRegisterRequest.fromJson(json.decode(str));
//
// String teacherRegisterRequestToJson(TeacherRegisterRequest data) =>
//     json.encode(data.toJson());
//
// class TeacherRegisterRequest {
//   String? id;
//   RegisterDetails? registerDetails;
//
//   TeacherRegisterRequest({
//     this.id,
//     this.registerDetails,
//   });
//
//   factory TeacherRegisterRequest.fromJson(Map<String, dynamic> json) =>
//       TeacherRegisterRequest(
//         registerDetails: json["register-details"] == null
//             ? null
//             : RegisterDetails.fromJson(json["register-details"]),
//       );
//
//   Map<String, dynamic> toJson() => {
//         "register-details": registerDetails?.toJson(),
//       };
//
//   DocumentReference get fireStoreRef =>
//       FirebaseFirestore.instance.collection('users').doc("$id");
//
//   Future<void> updateInfo() async {
//     await fireStoreRef.update(toJson());
//   }
// }
//
// class RegisterDetails {
//   String? firstName;
//   String? lastName;
//   String? teacherId;
//   String? grade;
//   String? mobileNo;
//   String? city;
//   String? userImageUrl;
//
//   RegisterDetails({
//     this.firstName,
//     this.lastName,
//     this.teacherId,
//     this.grade,
//     this.mobileNo,
//     this.city,
//     this.userImageUrl,
//   });
//
//   factory RegisterDetails.fromJson(Map<String, dynamic> json) =>
//       RegisterDetails(
//         firstName: json["firstName"],
//         lastName: json["lastName"],
//         teacherId: json["teacherId"],
//         grade: json["grade"],
//         mobileNo: json["mobileNo"],
//         city: json["city"],
//         userImageUrl: json["userImageUrl"],
//       );
//
//   Map<String, dynamic> toJson() => {
//         "firstName": firstName,
//         "lastName": lastName,
//         "teacherId": teacherId,
//         "grade": grade,
//         "mobileNo": mobileNo,
//         "city": city,
//         "userImageUrl": userImageUrl,
//       };
// }
