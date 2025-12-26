import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/Trip/trip_detail_data.dart';
import '../../models/Trip/trip_details_list.dart';
import '../../models/payment/paymets_with_users.dart';
import '../../models/payment/payment_response.dart';
import '../../models/response/trip_user_response.dart';
import '../firestore_services.dart';

class TripDataService with ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  String _imageUrl = '';

  String get imageUrl => _imageUrl;

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  List<TripDetailsList>? _tripDetailsList;

  List<TripDetailsList>? get tripDetailsList => _tripDetailsList;

  List<TripDetailsList>? _tripDetailsListPast;

  List<TripDetailsList>? get tripDetailsListPast => _tripDetailsListPast;

  List<TripDetailsList>? _tripDetailsListCurrent;

  List<TripDetailsList>? get tripDetailsListCurrent => _tripDetailsListCurrent;

  List<TripDetailsList>? _tripDetailsListFuture;

  List<TripDetailsList>? get tripDetailsListFuture => _tripDetailsListFuture;

  void setTripList(List<TripDetailsList>? tripDetailsList) {
    _tripDetailsList = tripDetailsList;

    if (tripDetailsList != null) {
      _tripDetailsListFuture =
          tripDetailsList.where((trip) => trip.tripStatus == "0").toList();
      _tripDetailsListCurrent =
          tripDetailsList.where((trip) => trip.tripStatus == "1").toList();
      _tripDetailsListPast =
          tripDetailsList.where((trip) => trip.tripStatus == "2").toList();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTripList({Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      FirestoreService firestoreService = FirestoreService();
      firestoreService.getTripStream().listen((snapshot) {
        _tripDetailsList =
            snapshot.docs.map((doc) => TripDetailsList.fromJson(doc)).toList();
        setTripList(_tripDetailsList);
      });
      onSuccess!();
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  Stream<List<TripDetailsList>?>? get userStream {
    if (_tripDetailsList != null) {
      return Stream.value(_tripDetailsList!);
    } else {
      return null;
    }
  }

  Future<void> uploadImage(
      {File? image, Function? onFail, Function? onSuccess}) async {
    if (image != null) {
      _isLoading = true;
      notifyListeners();
      try {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('trip-images/${DateTime.now().millisecondsSinceEpoch}');
        final uploadTask = storageRef.putFile(File(image.path));
        final snapshot = await uploadTask.whenComplete(() {});
        final downloadURL = await snapshot.ref.getDownloadURL();
        _imageUrl = downloadURL;
        _isLoading = false;
        notifyListeners();
        onSuccess!();
      } on FirebaseException catch (e) {
        _isLoading = false;
        notifyListeners();
        onFail!(e.message);
      }
    }
  }

  Future<void> addTrip(
      {TripDetails? tripDetails, Function? onFail, Function? onSuccess}) async {
    if (tripDetails != null) {
      _isLoading = true;
      notifyListeners();
      try {
        final docRef = firestore.collection('trips').doc(tripDetails.tripId);
        await docRef.set(tripDetails.toJson());
        _isLoading = false;
        notifyListeners();
        onSuccess!();
      } on FirebaseException catch (e) {
        _isLoading = false;
        notifyListeners();
        onFail!(e.message);
      }
    }
  }

  TripDetails? _tripDetails;

  TripDetails? get tripDetails => _tripDetails;

  Future<void> fetchTripById({String? tripId, Function? onFail}) async {
    _isLoading = true;
    notifyListeners();
    try {
      FirestoreService firestoreService = FirestoreService();
      firestoreService.getTripDetailsStream(tripId).listen((snapshot) {
        setTrip(TripDetails.fromJson(snapshot));
      });
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  void setTrip(TripDetails tripDetails) {
    _tripDetails = tripDetails;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSpecialNote(
      {String? tripId,
      String? note,
      Function? onFail,
      Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(tripId)
          .update({'specialNote': note});
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseException catch (e) {
      print('Error updating user status: $e');
      onFail!(e.message);
    }
  }

  Future<void> registerNewTrip(
      {String? tripId,
      String? userId,
      Function? onFail,
      Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await FirebaseFirestore.instance.collection('trips').doc(tripId).update({
        'tripMembers': FieldValue.arrayUnion([userId]),
      });
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error updating user status: $e');
      onFail!(e.message);
    }
  }

  EnrichedTripDetails? _tripDetailsWithUser;

  EnrichedTripDetails? get tripDetailsWithUser => _tripDetailsWithUser;

  Future<void> fetchTripDetailsWithUsers(
      {String? tripId, Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final docSnapshot = await FirebaseFirestore.instance
          .collection('trips')
          .doc(tripId)
          .get();

      if (!docSnapshot.exists) {
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final tripDetails = NewTripDetails.fromJson(docSnapshot);
      final tripMembersDetails =
          await Future.wait(tripDetails.tripMembers!.map((memberId) async {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(memberId)
            .get();
        return TripMembersDetail(
          id: userDoc.id,
          email: userDoc['email'],
          userType: userDoc['userType'],
          token: userDoc['token'],
          newRegisterDetails: NewRegisterDetails(
            userImageUrl: userDoc["register-details"]['userImageUrl'],
            firstName: userDoc["register-details"]['firstName'],
            lastName: userDoc["register-details"]['lastName'],
            mobileNo: userDoc["register-details"]['mobileNo'],
            grade: userDoc["register-details"]['grade'],
            studentId: userDoc["register-details"]['studentId'],
          ),
        );
      }));

      _tripDetailsWithUser = EnrichedTripDetails(
        newTripDetails: tripDetails,
        tripMembersDetails: tripMembersDetails,
      );

      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseException catch (e) {
      print('Error updating user status: $e');
      onFail!(e.message);
    }
  }

  Future<void> updateTripDetails(
      {TripDetails? tripDetails, Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await tripDetails?.updateInfo();
      onSuccess!();
    } on FirebaseException catch (e) {
      onFail!(e.message);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateTripStatus(
      {String? tripId,
      String? status,
      Function? onFail,
      Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(tripId)
          .update({'status': status});
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error updating trip status: $e');
      onFail!(e.message);
    }
  }

  Future<void> updateTripLiveLocation(
      {String? tripId,
      StartLocationNew? liveLocation,
      Function? onFail}) async {
    try {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(tripId)
          .update({'liveLocation': liveLocation?.toJson()});
    } on FirebaseException catch (e) {
      print('Error updating liveLocation status: $e');
      onFail!(e.message);
    }
  }

  Future<void> addPayment({
    PaymentResponse? paymentResponse,
    Function? onSuccess,
    Function? onFail,
  }) async {
    if (paymentResponse != null) {
      _isLoading = true;
      notifyListeners();
      try {
        final docRef =
            firestore.collection('payments').doc(paymentResponse.clientSecret);
        await docRef.set(paymentResponse.toJson());
        _isLoading = false;
        notifyListeners();
        onSuccess!();
      } on FirebaseException catch (e) {
        _isLoading = false;
        notifyListeners();
        onFail!(e.message);
      }
    }
  }

  List<PaymentsWithUsers>? _paymentsWithUsers;

  List<PaymentsWithUsers>? get paymentsWithUsers => _paymentsWithUsers;

  Future<void> fetchPaymentsWithUsers() async {
    _isLoading = true;
    notifyListeners();
    try {
      final paymentsCollection =
          FirebaseFirestore.instance.collection('payments');
      final querySnapshot = await paymentsCollection.get();

      _paymentsWithUsers =
          await Future.wait(querySnapshot.docs.map((paymentDoc) async {
        final studentId = paymentDoc['student_id'];
        final tripId = paymentDoc['trip_id'];
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .where('id', isEqualTo: studentId)
            .limit(1)
            .get();

        final tripDoc = await FirebaseFirestore.instance
            .collection('trips')
            .where('tripId', isEqualTo: tripId)
            .limit(1)
            .get();

        if (userDoc.docs.isNotEmpty && tripDoc.docs.isNotEmpty) {
          final userData = userDoc.docs.first;
          final tripData = tripDoc.docs.first;
          return PaymentsWithUsers(
              paymentId: paymentDoc.id,
              studentId: studentId,
              amount: paymentDoc['amount'],
              date: paymentDoc['date'],
              userName: userData['register-details']['firstName'] +
                      " " +
                      userData['register-details']['lastName'] ??
                  '',
              userImageUrl: userData['register-details']['userImageUrl'] ?? '',
              tripTitle: tripData["title"]);
        } else {
          return PaymentsWithUsers(
            paymentId: paymentDoc.id,
            studentId: studentId,
            amount: paymentDoc['amount'],
            date: paymentDoc['date'],
          );
        }
      }).toList());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error fetching payments with users: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  List<TripDetailsList>? _joinedTripDetailsList;

  List<TripDetailsList>? get joinedTripDetailsList => _joinedTripDetailsList;

  Future<void> fetchTripListAgainstUserId(
      {Function? onFail, String? userId}) async {
    _isLoading = true;
    notifyListeners();
    try {
      FirestoreService firestoreService = FirestoreService();
      firestoreService.getTripStream().listen((snapshot) {
        List<TripDetailsList>? _joinedTrips =
            snapshot.docs.map((doc) => TripDetailsList.fromJson(doc)).toList();
        _joinedTripDetailsList = _joinedTrips
            .where((trip) => trip.tripMembers!.contains(userId))
            .toList();
        setJoinedTrip(_joinedTripDetailsList);
      });
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  void setJoinedTrip(List<TripDetailsList>? joinedTripDetailsList) {
    _joinedTripDetailsList = joinedTripDetailsList;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateTripCurrentStatus(
      {String? tripId,
      String? tripStatus,
      Function? onFail,
      Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await FirebaseFirestore.instance
          .collection('trips')
          .doc(tripId)
          .update({'tripStatus': tripStatus});
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseException catch (e) {
      print('Error updating user status: $e');
      onFail!(e.message);
    }
  }
}
