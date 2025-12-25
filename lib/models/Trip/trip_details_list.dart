// To parse this JSON data, do
//
//     final tripDetailsList = tripDetailsListFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

List<TripDetailsList> tripDetailsListFromJson(String str) =>
    List<TripDetailsList>.from(
        json.decode(str).map((x) => TripDetailsList.fromJson(x)));

String tripDetailsListToJson(List<TripDetailsList> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TripDetailsList {
  String? tripId;
  String? status;
  String? title;
  String? description;
  String? bannerUrl;
  String? teacherId;
  String? startDate;
  String? endDate;
  String? specialNote;
  String? tripStatus;
  StartLocation? startLocation;
  List<Place>? places;
  List<String>? tripMembers;

  TripDetailsList({
    this.tripId,
    this.status,
    this.title,
    this.description,
    this.bannerUrl,
    this.teacherId,
    this.startDate,
    this.endDate,
    this.tripStatus,
    this.specialNote,
    this.startLocation,
    this.places,
    this.tripMembers,
  });

  factory TripDetailsList.fromJson(
          QueryDocumentSnapshot<Map<String, dynamic>> json) =>
      TripDetailsList(
        tripId: json["tripId"],
        status: json["status"],
        title: json["title"],
        description: json["description"],
        bannerUrl: json["bannerUrl"],
        teacherId: json["teacherId"],
        startDate: json["startDate"],
        tripStatus: json["tripStatus"],
        endDate: json["endDate"],
        specialNote: json["specialNote"],
        startLocation: json["startLocation"] == null
            ? null
            : StartLocation.fromJson(json["startLocation"]),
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
        "tripStatus": tripStatus,
        "endDate": endDate,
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

class StartLocation {
  String? lat;
  String? lng;

  StartLocation({
    this.lat,
    this.lng,
  });

  factory StartLocation.fromJson(Map<String, dynamic> json) => StartLocation(
        lat: json["lat"],
        lng: json["lng"],
      );

  Map<String, dynamic> toJson() => {
        "lat": lat,
        "lng": lng,
      };
}
