// To parse this JSON data, do
//
//     final tripDetails = tripDetailsFromJson(jsonString);

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

TripDetails tripDetailsFromJson(String str) =>
    TripDetails.fromJson(json.decode(str));

String tripDetailsToJson(TripDetails data) => json.encode(data.toJson());

class TripDetails {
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
  StartLocation? liveLocation;
  List<PlaceDetails>? places;
  List<String>? tripMembers;

  TripDetails({
    this.tripId,
    this.status,
    this.title,
    this.tripStatus,
    this.description,
    this.bannerUrl,
    this.teacherId,
    this.startDate,
    this.endDate,
    this.specialNote,
    this.startLocation,
    this.liveLocation,
    this.places,
    this.tripMembers,
  });

  factory TripDetails.fromJson(DocumentSnapshot<Map<String, dynamic>> json) =>
      TripDetails(
        tripId: json["tripId"],
        status: json["status"],
        title: json["title"],
        tripStatus: json["tripStatus"],
        description: json["description"],
        bannerUrl: json["bannerUrl"],
        teacherId: json["teacherId"],
        startDate: json["startDate"],
        endDate: json["endDate"],
        specialNote: json["specialNote"],
        startLocation: json["startLocation"] == null
            ? null
            : StartLocation.fromJson(json["startLocation"]),
        liveLocation: json["liveLocation"] == null
            ? null
            : StartLocation.fromJson(json["liveLocation"]),
        places: json["places"] == null
            ? []
            : List<PlaceDetails>.from(
                json["places"]!.map((x) => PlaceDetails.fromJson(x))),
        tripMembers: json["tripMembers"] == null
            ? []
            : List<String>.from(json["tripMembers"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "tripId": tripId,
        "status": status,
        "title": title,
        "tripStatus": tripStatus,
        "description": description,
        "bannerUrl": bannerUrl,
        "teacherId": teacherId,
        "startDate": startDate,
        "endDate": endDate,
        "specialNote": specialNote,
        "startLocation": startLocation?.toJson(),
        "liveLocation": liveLocation?.toJson(),
        "places": places == null
            ? []
            : List<dynamic>.from(places!.map((x) => x.toJson())),
        "tripMembers": tripMembers == null
            ? []
            : List<dynamic>.from(tripMembers!.map((x) => x)),
      };

  DocumentReference get fireStoreRef =>
      FirebaseFirestore.instance.collection('trips').doc("$tripId");

  Future<void> updateInfo() async {
    await fireStoreRef.update(toJson());
  }
}

class PlaceDetails {
  String? id;
  String? placeName;
  String? placeDesc;
  String? placeUrl;
  String? lat;
  String? lng;
  String? status;

  PlaceDetails({
    this.id,
    this.placeName,
    this.placeDesc,
    this.placeUrl,
    this.lat,
    this.lng,
    this.status,
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) => PlaceDetails(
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
