import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/request/create_post_request.dart';
import '../../models/response/post_details_list_with_user.dart';
import '../firestore_services.dart';

class PostService with ChangeNotifier {
  bool _isLoading = false;
  List<String> _imageUrls = [];

  bool get isLoading => _isLoading;

  List<String> get imageUrls => _imageUrls;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> uploadImage(
      {List<XFile?>? imageFiles, Function? onFail, Function? onSuccess}) async {
    if (imageFiles != null) {
      _imageUrls = [];
      _isLoading = true;
      notifyListeners();

      try {
        for (XFile? imageFile in imageFiles) {
          final storageRef = FirebaseStorage.instance.ref().child(
              'post-images/${DateTime.now().millisecondsSinceEpoch}-${imageFile?.name}');
          final uploadTask = storageRef.putFile(File(imageFile?.path ?? ""));
          final snapshot = await uploadTask.whenComplete(() {});
          final downloadURL = await snapshot.ref.getDownloadURL();
          _imageUrls.add(downloadURL);
        }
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

  Future<void> createPost(
      {PostDetails? postDetails, Function? onFail, Function? onSuccess}) async {
    if (postDetails != null) {
      _isLoading = true;
      notifyListeners();
      try {
        final docRef = firestore.collection('post').doc(postDetails.postId);
        await docRef.set(postDetails.toJson());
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

  List<PostDetailsListWithUser> _posts = [];

  List<PostDetailsListWithUser> get posts => _posts;

  Future<void> fetchPostListByTrips(
      {String? tripId, Function? onFail, Function? onSuccess}) async {
    _posts = [];
    _isLoading = true;
    notifyListeners();
    try {
      FirestoreService firestoreService = FirestoreService();
      firestoreService
          .getPostStreamWithUsers(tripId ?? "")
          .listen((snapshot) async {
        _posts = snapshot;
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
}
