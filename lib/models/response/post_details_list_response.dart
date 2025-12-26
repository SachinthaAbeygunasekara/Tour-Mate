// To parse this JSON data, do
//
//     final postDetailsList = postDetailsListFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

List<PostDetailsList> postDetailsListFromJson(String str) => List<PostDetailsList>.from(json.decode(str).map((x) => PostDetailsList.fromJson(x)));

String postDetailsListToJson(List<PostDetailsList> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PostDetailsList {
  String? tripId;
  String? postId;
  String? userId;
  String? postTime;
  List<String>? imgUrlList;
  String? textPost;
  bool? pinPost;
  bool? status;

  PostDetailsList({
    this.tripId,
    this.postId,
    this.userId,
    this.postTime,
    this.imgUrlList,
    this.textPost,
    this.pinPost,
    this.status,
  });

  factory PostDetailsList.fromJson(QueryDocumentSnapshot<Map<String, dynamic>> json) => PostDetailsList(
    tripId: json["tripId"],
    postId: json["postId"],
    userId: json["userId"],
    postTime: json["postTime"],
    imgUrlList: json["imgUrlList"] == null ? [] : List<String>.from(json["imgUrlList"]!.map((x) => x)),
    textPost: json["textPost"],
    pinPost: json["pinPost"],
    status: json["status"],
  );

  Map<String, dynamic> toJson() => {
    "tripId": tripId,
    "postId": postId,
    "userId": userId,
    "postTime": postTime,
    "imgUrlList": imgUrlList == null ? [] : List<dynamic>.from(imgUrlList!.map((x) => x)),
    "textPost": textPost,
    "pinPost": pinPost,
    "status": status,
  };
}
