
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app/model/data/user_model.dart';

class FirestoreDatasource {

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> saveToken(UserModel user) async {
    await firestore
        .collection("users")
        .doc(user.uid)
        .set(user.toJson());
  }
}
