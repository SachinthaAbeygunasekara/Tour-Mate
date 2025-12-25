import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/Teacher/all_teachers_list_data.dart';

class TeachersService extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<AllTeachersListData> _teachers = [];

  List<AllTeachersListData> get teachers => _teachers;

  Future<void> fetchTeachers() async {
    final firestore = FirebaseFirestore.instance;
    final querySnapshot = await firestore
        .collection('users')
        .where('userType', isEqualTo: 'TEACHER')
        .where('requestStatus', isEqualTo: 'APPROVED')
        .get();
    _teachers = querySnapshot.docs
        .map((doc) => AllTeachersListData.fromJson(doc))
        .toList();
    notifyListeners();
  }
}
