// To parse this JSON data, do
//
//     final enrichedTripDetails = enrichedTripDetailsFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

EnrichedTripDetails enrichedTripDetailsFromJson(String str) =>
    EnrichedTripDetails.fromJson(json.decode(str));

String enrichedTripDetailsToJson(EnrichedTripDetails data) =>
    json.encode(data.toJson());

class EnrichedTripDetails {
  NewTripDetails? newTripDetails;
  List<TripMembersDetail>? tripMembersDetails;

  EnrichedTripDetails({
    this.newTripDetails,
    this.tripMembersDetails,
  });

  factory EnrichedTripDetails.fromJson(Map<String, dynamic> json) =>
      EnrichedTripDetails(
        newTripDetails: json["newTripDetails"] == null
            ? null
            : NewTripDetails.fromJson(json["newTripDetails"]),
        tripMembersDetails: json["tripMembersDetails"] == null
            ? []
            : List<TripMembersDetail>.from(json["tripMembersDetails"]!
                .map((x) => TripMembersDetail.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "newTripDetails": newTripDetails?.toJson(),
        "tripMembersDetails": tripMembersDetails == null
            ? []
            : List<dynamic>.from(tripMembersDetails!.map((x) => x.toJson())),
      };
}

class NewTripDetails {
  String? tripId;
  String? status;
  String? title;
  String? description;
  String? bannerUrl;
  String? teacherId;
  String? startDate;
  String? tripStatus;
  String? endDate;
  String? specialNote;
  StartLocationNew? startLocation;
  List<Place>? places;
  List<String>? tripMembers;

  NewTripDetails({
    this.tripId,
    this.status,
    this.title,
    this.description,
    this.bannerUrl,
    this.tripStatus,
    this.teacherId,
    this.startDate,
    this.endDate,
    this.specialNote,
    this.startLocation,
    this.places,
    this.tripMembers,
  });

  factory NewTripDetails.fromJson(
          DocumentSnapshot<Map<String, dynamic>> json) =>
      NewTripDetails(
        tripId: json["tripId"],
        status: json["status"],
        title: json["title"],
        description: json["description"],
        bannerUrl: json["bannerUrl"],
        teacherId: json["teacherId"],
        tripStatus: json["tripStatus"],
        startDate: json["startDate"],
        endDate: json["endDate"],
        specialNote: json["specialNote"],
        startLocation: json["startLocation"] == null
            ? null
            : StartLocationNew.fromJson(json["startLocation"]),
        places: json["places"] == null
            ? []
            : List<Place>.from(json["places"]!.map((x) => Place.fromJson(x))),
        tripMembers: json["tripMembers"] == null
            ? []
            : List<String>.from(json["tripMembers"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "tripId": tripId,
        "status": status,
        "title": title,
        "description": description,
        "bannerUrl": bannerUrl,
        "teacherId": teacherId,
        "startDate": startDate,
        "endDate": endDate,
        "tripStatus": tripStatus,
        "specialNote": specialNote,
        "startLocation": startLocation?.toJson(),
        "places": places == null
            ? []
            : List<dynamic>.from(places!.map((x) => x.toJson())),
        "tripMembers": tripMembers == null
            ? []
            : List<dynamic>.from(tripMembers!.map((x) => x)),
      };
}

class Place {
  String? id;
  String? placeName;
  String? placeDesc;
  String? placeUrl;
  String? lat;
  String? lng;
  String? status;

  Place({
    this.id,
    this.placeName,
    this.placeDesc,
    this.placeUrl,
    this.lat,
    this.lng,
    this.status,
  });

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        id: json["id"],
        placeName: json["placeName"],
        placeDesc: json["placeDesc"],
        placeUrl: json["placeUrl"],
        lat: json["lat"],
        lng: json["lng"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "placeName": placeName,
        "placeDesc": placeDesc,
        "placeUrl": placeUrl,
        "lat": lat,
        "lng": lng,
        "status": status,
      };
}

class StartLocationNew {
  String? lat;
  String? lng;

  StartLocationNew({
    this.lat,
    this.lng,
  });

  factory StartLocationNew.fromJson(Map<String, dynamic> json) =>
      StartLocationNew(
        lat: json["lat"],
        lng: json["lng"],
      );

  Map<String, dynamic> toJson() => {
        "lat": lat,
        "lng": lng,
      };
}

class TripMembersDetail {
  String? id;
  String? email;
  String? userType;
  String? token;
  NewRegisterDetails? newRegisterDetails;

  TripMembersDetail({
    this.id,
    this.email,
    this.userType,
    this.token,
    this.newRegisterDetails,
  });

  factory TripMembersDetail.fromJson(Map<String, dynamic> json) =>
      TripMembersDetail(
        id: json["id"],
        email: json["email"],
        userType: json["userType"],
        token: json["token"],
        newRegisterDetails: json["register-details"] == null
            ? null
            : NewRegisterDetails.fromJson(json["register-details"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "email": email,
        "userType": userType,
        "token": token,
        "register-details": newRegisterDetails?.toJson(),
      };
}

class NewRegisterDetails {
  String? firstName;
  String? lastName;
  String? studentId;
  String? grade;
  String? mobileNo;
  String? userImageUrl;

  NewRegisterDetails({
    this.firstName,
    this.lastName,
    this.studentId,
    this.grade,
    this.mobileNo,
    this.userImageUrl,
  });

  factory NewRegisterDetails.fromJson(Map<String, dynamic> json) =>
      NewRegisterDetails(
        firstName: json["firstName"],
        lastName: json["lastName"],
        studentId: json["studentId"],
        grade: json["grade"],
        mobileNo: json["mobileNo"],
        userImageUrl: json["userImageUrl"],
      );

  Map<String, dynamic> toJson() => {
        "firstName": firstName,
        "lastName": lastName,
        "studentId": studentId,
        "grade": grade,
        "mobileNo": mobileNo,
        "userImageUrl": userImageUrl,
      };
}
