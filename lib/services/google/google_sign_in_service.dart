import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:internovate_admin_panel/services/database/user/user_service.dart';
import '../../models/user/user_model.dart';

class GoogleSignInService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential?> signInWithGoogle() async {
    try {
      EasyLoading.show(status: "Please wait...");

      // ✅ Web ke liye Firebase ka popup login
      final googleProvider = GoogleAuthProvider();
      googleProvider.setCustomParameters({'prompt': 'select_account'});

      final UserCredential userCredential =
      await _auth.signInWithPopup(googleProvider);

      final User? user = userCredential.user;

      if (user != null) {
        UserModel userModel = UserModel(
          userId: user.uid,
          username: user.displayName ?? '',
          email: user.email ?? '',
          imageUrl: user.photoURL,
          about: "",
          phone: '',
          isAdmin: true,
          token: "",
          createdAt: Timestamp.now(),
        );

        await UserService().addUser(userModel);
      }

      EasyLoading.dismiss();
      return userCredential;
    } catch (e) {
      EasyLoading.dismiss();
      print("Google Sign-In Error (Web): $e");
      return null;
    }
  }
}
