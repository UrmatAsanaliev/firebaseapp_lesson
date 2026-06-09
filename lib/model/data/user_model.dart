import 'package:firebase_auth/firebase_auth.dart';

class UserModel {
  final String uid;
  final String? email;
  final String? displayName;
  final String? fcmToken;

  UserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.fcmToken,
  });


  factory UserModel.fromFirebase(User user) {
    return UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "uid": uid,
      "email": email,
      "name": displayName,
      "fcmToken": fcmToken
    };
  }
}