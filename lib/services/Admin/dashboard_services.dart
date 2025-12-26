import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../utils/enums.dart';

class DashboardService extends ChangeNotifier {
  AdminDashboard? _dashboardValues;

  AdminDashboard? get dashboardValues => _dashboardValues;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<AdminDashboard?> fetchCounts() async {
    _isLoading = true;
    notifyListeners();
    try {
      QuerySnapshot userSnapshot =
          await FirebaseFirestore.instance.collection('users').get();
      int usersLength = userSnapshot.docs.length;

      QuerySnapshot teachers = await FirebaseFirestore.instance
          .collection('users')
          .where('userType', isEqualTo: UserRoleType.TEACHER.name)
          .get();
      int teachersLength = teachers.docs.length;

      QuerySnapshot students = await FirebaseFirestore.instance
          .collection('users')
          .where('userType', isEqualTo: UserRoleType.STUDENT.name)
          .get();
      int studentsLength = students.docs.length;

      QuerySnapshot parents = await FirebaseFirestore.instance
          .collection('users')
          .where('userType', isEqualTo: UserRoleType.PARENT.name)
          .get();
      int parentsLength = parents.docs.length;

      QuerySnapshot tripSnapshot =
          await FirebaseFirestore.instance.collection('trips').get();
      int tripCount = tripSnapshot.docs.length;

      _dashboardValues = AdminDashboard(
          usersCount: usersLength,
          studentCount: studentsLength,
          teachersCount: teachersLength,
          parentCount: parentsLength,
          tripCount: tripCount);
      _isLoading = false;
      notifyListeners();
      return _dashboardValues;
    } catch (e) {
      print('Error fetching counts: $e');
    }
    _isLoading = false;
    notifyListeners();
    return null;
  }
}

class AdminDashboard {
  int? tripCount;
  int? usersCount;

  AdminDashboard(
      {this.tripCount,
      this.usersCount,
      this.teachersCount,
      this.studentCount,
      this.parentCount});

  int? teachersCount;
  int? studentCount;
  int? parentCount;
}
