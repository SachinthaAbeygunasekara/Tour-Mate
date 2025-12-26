// To parse this JSON data, do
//
//     final postDetailsListWithUser = postDetailsListWithUserFromJson(jsonString);

import 'dart:convert';

List<PostDetailsListWithUser> postDetailsListWithUserFromJson(String str) =>
    List<PostDetailsListWithUser>.from(
        json.decode(str).map((x) => PostDetailsListWithUser.fromJson(x)));

String postDetailsListWithUserToJson(List<PostDetailsListWithUser> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PostDetailsListWithUser {
  String? tripId;
  String? postId;
  String? userId;
  String? postTime;
  List<String>? imgUrlList;
  String? textPost;
  bool? pinPost;
  bool? status;
  String? firstName;
  String? lastName;
  String? userImageUrl;
  String? userType;

  PostDetailsListWithUser({
    this.tripId,
    this.postId,
    this.userId,
    this.postTime,
    this.imgUrlList,
    this.textPost,
    this.pinPost,
    this.status,
    this.firstName,
    this.lastName,
    this.userImageUrl,
    this.userType,
  });

  factory PostDetailsListWithUser.fromJson(Map<String, dynamic> json) =>
      PostDetailsListWithUser(
        tripId: json["tripId"],
        postId: json["postId"],
        userId: json["userId"],
        postTime: json["postTime"],
        imgUrlList: json["imgUrlList"] == null
            ? []
            : List<String>.from(json["imgUrlList"]!.map((x) => x)),
        textPost: json["textPost"],
        pinPost: json["pinPost"],
        status: json["status"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        userImageUrl: json["userImageUrl"],
        userType: json["userType"],
      );

  Map<String, dynamic> toJson() => {
        "tripId": tripId,
        "postId": postId,
        "userId": userId,
        "postTime": postTime,
        "imgUrlList": imgUrlList == null
            ? []
            : List<dynamic>.from(imgUrlList!.map((x) => x)),
        "textPost": textPost,
        "pinPost": pinPost,
        "status": status,
        "firstName": firstName,
        "lastName": lastName,
        "userImageUrl": userImageUrl,
        "userType": userType,
      };
}
