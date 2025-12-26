import 'package:cloud_firestore/cloud_firestore.dart';

class UserData {
  String? id;
  String? email;
  String? password;
  String? userType;
  bool? status;
  String? requestStatus;
  String? token;
  String? connectionCode;
  List<String>? connections;

  UserData(
      {this.id,
      this.email,
      this.password,
      this.userType,
      this.connections,
      this.token,
      this.connectionCode,
      this.status = false,
      this.requestStatus});

  DocumentReference get fireStoreRef =>
      FirebaseFirestore.instance.doc("users/$id");

  Future<void> saveInfo() async {
    await fireStoreRef.set(toMap());
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "email": email,
      "userType": userType,
      "status": status,
      "requestStatus": requestStatus,
      "connectionCode": connectionCode,
      "token": token,
      "connections": connections == null
          ? []
          : List<dynamic>.from(connections!.map((x) => x)),
    };
  }

  UserData.fromDocument(DocumentSnapshot? document) {
    id = document?.id;
    final data = document?.data() as Map<String, dynamic>?;
    email = data?['email'] as String?;
    userType = data?['userType'] as String?;
    status = data?['status'] as bool?;
    requestStatus = data?['requestStatus'] as String?;
    token = data?['token'] as String?;
    connectionCode = data?['connectionCode'] as String?;
  }

  factory UserData.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data()!;
    return UserData(
      id: snapshot.id,
      email: data['email'],
      requestStatus: data['requestStatus'],
      userType: data['userType'],
      status: data["status"],
      token: data["token"],
      connectionCode: data["connectionCode"],
    );
  }
}
