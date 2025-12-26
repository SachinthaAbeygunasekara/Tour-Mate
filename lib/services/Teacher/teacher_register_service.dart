// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import '../../models/student_register_data.dart';
// import '../../models/user_data.dart';
// import '../../utils/enums.dart';
// import '../firestore_services.dart';
//
// class TeacherRegisterService extends ChangeNotifier {
//   String _imageUrl = '';
//
//   String get imageUrl => _imageUrl;
//
//   bool _isLoading = false;
//
//   bool get isLoading => _isLoading;
//
//   bool _status = false;
//
//   bool get status => _status;
//
//   final FirebaseFirestore firestore = FirebaseFirestore.instance;
//   UserData? _user;
//
//   UserData? get user => _user;
//
//   void setUser(UserData user) {
//     _user = user;
//     _isLoading = false;
//     notifyListeners();
//   }
//
//   Future<void> fetchUser(String userId) async {
//     _isLoading = true;
//     notifyListeners();
//     FirestoreService firestoreService = FirestoreService();
//     firestoreService.getUserStream(userId).listen((snapshot) {
//       setUser(UserData.fromFirestore(snapshot));
//     });
//   }
//
//   Stream<UserData>? get userStream {
//     if (_user != null) {
//       // Assuming you have a mechanism to update the user's status in real-time
//       // (e.g., using a Cloud Function or a background service)
//       return Stream.value(_user!);
//     } else {
//       return null;
//     }
//   }
//
//   Future<void> updateStatus(bool newStatus) async {
//     _status = newStatus;
//     notifyListeners();
//   }
//
//   Future<void> uploadImage(
//       {File? image, Function? onFail, Function? onSuccess}) async {
//     if (image != null) {
//       _isLoading = true;
//       notifyListeners();
//       try {
//         final storageRef = FirebaseStorage.instance
//             .ref()
//             .child('user-images/${DateTime.now().millisecondsSinceEpoch}');
//         final uploadTask = storageRef.putFile(File(image.path));
//         final snapshot = await uploadTask.whenComplete(() {});
//         final downloadURL = await snapshot.ref.getDownloadURL();
//         _imageUrl = downloadURL;
//         onSuccess!();
//       } on FirebaseException catch (e) {
//         onFail!(e.message);
//       } finally {
//         _isLoading = false;
//         notifyListeners();
//       }
//     }
//   }
//
//   Future<void> updateUser(
//       {String? id,
//       UserRegisterData? userRegisterData,
//       Function? onFail,
//       Function? onSuccess}) async {
//     _isLoading = true;
//     notifyListeners();
//     try {
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(id)
//           .update(userRegisterData!.toJson());
//       _isLoading = false;
//       notifyListeners();
//       onSuccess!();
//     } on FirebaseException catch (e) {
//       _isLoading = false;
//       notifyListeners();
//       onFail!(e.message);
//       print('Error updating user: $e');
//     }
//   }
//
//   Future<void> updateUserActiveStatus(String userId) async {
//     _isLoading = true;
//     notifyListeners();
//     try {
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(userId)
//           .update({'requestStatus': RequestStatus.REQUESTED.name});
//       _isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       print('Error updating user status: $e');
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }
