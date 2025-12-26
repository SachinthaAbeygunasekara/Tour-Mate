// To parse this JSON data, do
//
//     final postDetails = postDetailsFromJson(jsonString);

import 'dart:convert';

PostDetails postDetailsFromJson(String str) =>
    PostDetails.fromJson(json.decode(str));

String postDetailsToJson(PostDetails data) => json.encode(data.toJson());

class PostDetails {
  String? tripId;
  String? postId;
  String? userId;
  String? postTime;
  List<String>? imgUrlList;
  String? textPost;
  bool? pinPost;
  bool? status;

  PostDetails({
    this.tripId,
    this.postId,
    this.userId,
    this.postTime,
    this.imgUrlList,
    this.textPost,
    this.pinPost,
    this.status,
  });

  factory PostDetails.fromJson(Map<String, dynamic> json) => PostDetails(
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
      };
}
