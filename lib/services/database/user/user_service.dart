import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/user/user_model.dart';

class UserService{

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new user to Firestore
  /// - Creates a document in the `users` collection with the user's ID
  /// - Converts the `UserModel` to JSON before storing
  Future<void> addUser(UserModel userModel) async {
    await _firestore
        .collection("users")
        .doc(userModel.userId)
        .set(userModel.toJson());
  }

}