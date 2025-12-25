import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '../cloud_service/local_storage.dart';
import '../models/all_student_data.dart';
import '../models/request/all_users_data.dart';
import '../utils/app_constants.dart';
import '../utils/enums.dart';
import 'firestore_services.dart';

class GetStudentDataService extends ChangeNotifier {
  LocalDataSource _appSharedData = LocalDataSource();
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  AllStudentData? _user;

  AllStudentData? get user => _user;
  String _imageUrl = '';

  String get imageUrl => _imageUrl;

  Future<void> fetchStudentDetails(String userId) async {
    _isLoading = true;
    notifyListeners();
    FirestoreService firestoreService = FirestoreService();
    firestoreService.getUserStream(userId).listen((snapshot) {
      setUser(AllStudentData.fromJson(snapshot));
    });
  }

  Future<void> setUser(AllStudentData user) async {
    _user = user;
    await _appSharedData.setUserData(user);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateStudentDetails(
      {AllStudentData? studentDetails,
      Function? onFail,
      Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await studentDetails?.updateInfo();
      onSuccess!();
    } on FirebaseException catch (e) {
      onFail!(e.message);
    } finally {
      _isLoading = false;
      notifyListeners();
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
            .child('user-images/${DateTime.now().millisecondsSinceEpoch}');
        final uploadTask = storageRef.putFile(File(image.path));
        final snapshot = await uploadTask.whenComplete(() {});
        final downloadURL = await snapshot.ref.getDownloadURL();
        _imageUrl = downloadURL;
        onSuccess!();
      } on FirebaseException catch (e) {
        onFail!(e.message);
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  List<AllUsersData>? _allUsersData;

  List<AllUsersData>? get allUsersData => _allUsersData;

  List<AllUsersData>? _allUsersDataReq;

  List<AllUsersData>? get allUsersDataReq => _allUsersDataReq;

  List<AllUsersData>? _allUsersDataApr;

  List<AllUsersData>? get allUsersDataApr => _allUsersDataApr;

  Future<void> fetchAllUsersList(
      {Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      FirestoreService firestoreService = FirestoreService();
      firestoreService.getAllUserStream().listen((snapshot) {
        List<AllUsersData>? allUsersData =
            snapshot.docs.map((doc) => AllUsersData.fromJson(doc)).toList();
        _allUsersData = allUsersData;

        _allUsersDataReq = allUsersData
            .where((user) =>
                user.requestStatus == RequestStatus.REQUESTED.name &&
                user.userType != UserRoleType.ADMIN.name)
            .toList();
        _allUsersDataApr = allUsersData
            .where((user) =>
                user.requestStatus == RequestStatus.APPROVED.name &&
                user.userType != UserRoleType.ADMIN.name)
            .toList();

        _isLoading = false;
        notifyListeners();
      });
      onSuccess!();
    } on FirebaseException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  Future<void> updateUserPushToken(
      {String? userId, String? pushToken, Function? onFail}) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'token': pushToken});
    } on FirebaseException catch (e) {
      print('Error updating pushToken : $e');
      onFail!(e.message);
    }
  }

  Future<List<AllStudentData>?> getUserDetailsAgainstIdList(
      List<String> userIds) async {
    List<AllStudentData>? userData;
    _isLoading = true;
    notifyListeners();
    try {
      List<Future<DocumentSnapshot<Map<String, dynamic>>>> futures = userIds
          .map((userId) =>
              FirebaseFirestore.instance.collection('users').doc(userId).get())
          .toList();

      List<DocumentSnapshot<Map<String, dynamic>>> docs =
          await Future.wait(futures);

      userData = docs
          .where((doc) => doc.exists)
          .map((doc) => AllStudentData.fromJson(doc))
          .toList();

      _isLoading = false;
      notifyListeners();
      return userData;
    } catch (e) {
      print('Error fetching user data: $e');
      userData = [];
      _isLoading = false;
      notifyListeners();
      return userData;
    }
  }

  Future<AllUsersData?> getUserByConnectionCode(
      {String? keyValue,
      String? searchValue,
      Function? onFail,
      Function? notFound}) async {
    AllUsersData? userData;
    _isLoading = true;
    notifyListeners();
    try {
      QuerySnapshot<Map<String, dynamic>> querySnapshot =
          await FirebaseFirestore.instance
              .collection('users')
              .where(keyValue!, isEqualTo: searchValue)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        userData = AllUsersData.fromJson(querySnapshot.docs.first);
      } else {
        userData = null;
        notFound!();
      }
      _isLoading = false;
      notifyListeners();
      return userData;
    } on FirebaseException catch (e) {
      print('Error fetching user by connection code: $e');
      userData = null;
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
      return userData;
    }
  }

  Future<void> updateUserConnection(
      {String? userId,
      String? connectionId,
      Function? onFail,
      Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'connections': FieldValue.arrayUnion([connectionId]),
      });
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseException catch (e) {
      print('Error updating connection : $e');
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }
}
