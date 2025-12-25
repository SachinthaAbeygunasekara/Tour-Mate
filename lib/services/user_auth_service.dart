import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tourmate/models/user_data.dart';

class UserAuth extends ChangeNotifier {
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? _userRole;

  String? get userRole => _userRole;

  UserAuth() {
    loadLoggedUser();
  }

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  UserData? user;

  Future<void> signIn(
      {UserData? userData, Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final UserCredential result = await auth.signInWithEmailAndPassword(
          email: userData?.email ?? "", password: userData?.password ?? "");

      await loadLoggedUser(firebaseUser: result.user);

      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  Future<void> signUp(
      {UserData? userData, Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final UserCredential result = await auth.createUserWithEmailAndPassword(
          email: userData?.email ?? "", password: userData?.password ?? "");

      userData?.id = result.user?.uid;

      await userData?.saveInfo();
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  Future<void> passwordReset(
      {UserData? userData, Function? onFail, Function? onSuccess}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await auth.sendPasswordResetEmail(email: userData?.email ?? "");
      _isLoading = false;
      notifyListeners();
      onSuccess!();
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      onFail!(e.message);
    }
  }

  Future<void> loadLoggedUser({User? firebaseUser}) async {
    final User? currentUser = firebaseUser ?? auth.currentUser;
    if (currentUser != null) {
      final DocumentSnapshot documentUse =
          await firestore.collection("users").doc(currentUser.uid).get();
      user = UserData?.fromDocument(documentUse);

      notifyListeners();
    }
  }

  Future<void> fetchUserRole(String? userId) async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (snapshot.exists) {
        _userRole = snapshot.get('userType');
        notifyListeners();
      } else {
        print('User not found');
      }
    } catch (e) {
      print('Error fetching user status: $e');
    }
  }
}
