import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tourmate/utils/enums.dart';

import '../models/response/post_details_list_with_user.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream(String userId) {
    return _firestore.collection('users').doc(userId).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTripStream() {
    return _firestore
        .collection('trips')
        .snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getTripDetailsStream(
      String? tripId) {
    return _firestore.collection('trips').doc(tripId).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getPostStream(String tripId) {
    return _firestore
        .collection('post')
        .where('tripId', isEqualTo: tripId)
        .where('status', isEqualTo: true)
        .snapshots();
  }

  Stream<List<PostDetailsListWithUser>> getPostStreamWithUsers(String tripId) {
    return _firestore
        .collection('post')
        .where('tripId', isEqualTo: tripId)
        .where('status', isEqualTo: true)
        .snapshots()
        .asyncMap((postsSnapshot) async {
      final posts = postsSnapshot.docs.map((doc) => doc.data()).toList();
      final userFutures = posts.map((post) =>
          _firestore.collection('users').doc(post['userId']).snapshots().first);
      final users = await Future.wait(userFutures);

      return posts.asMap().entries.map((entry) {
        final post = entry.value;
        final user = users[entry.key].data();
        return PostDetailsListWithUser(
            postId: post['postId'],
            textPost: post['textPost'],
            userId: post['userId'],
            imgUrlList: post['imgUrlList'] == null
                ? []
                : List<String>.from(post["imgUrlList"]!.map((x) => x)),
            postTime: post['postTime'],
            status: post['status'],
            tripId: post['tripId'],
            pinPost: post['pinPost'],
            userImageUrl: user?['register-details']['userImageUrl'],
            firstName: user?['register-details']['firstName'],
            lastName: user?['register-details']['lastName'],
            userType: user?["userType"]);
      }).toList();
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getAllUserStream() {
    return _firestore
        .collection('users')
        .where("requestStatus", isNotEqualTo: RequestStatus.PENDING.name)
        .snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getPaymentStream(
      String? tripId) {
    return _firestore.collection('payments').doc(tripId).snapshots();
  }
}
