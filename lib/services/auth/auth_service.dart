import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';

import '../../config/colors/app_colors.dart';
import '../../models/user/user_model.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ✅ SIGNUP
  Future<String?> signUpWithEmail(
      String email, String password, String username, String phone) async {
    try {
      EasyLoading.show(status: "Creating account...");
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      if (!userCredential.user!.emailVerified) {

        await userCredential.user!.sendEmailVerification();
      }

      UserModel userModel = UserModel(
        userId: userCredential.user!.uid,
        username: username,
        email: email,
        phone: phone,
        isAdmin: true, // ✅ Only Admin Panel
        token: "",
        createdAt: Timestamp.now(),
      );

      await FirebaseFirestore.instance
          .collection("users")
          .doc(userModel.userId)
          .set(userModel.toJson());
      await _auth.signOut();

      EasyLoading.dismiss();
      return null;
    } on FirebaseAuthException catch (e) {
      EasyLoading.dismiss();
      return e.message ?? "Something went wrong!";
    } catch (e) {
      EasyLoading.dismiss();
      return e.toString();
    }
  }

  // ✅ LOGIN
  Future<String?> signInWithEmail(String email, String password) async {
    try {
      EasyLoading.show(status: "Logging in...");
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!userCredential.user!.emailVerified) {
        await _auth.signOut();
        EasyLoading.dismiss();
        return "Please verify your email before login.";
      }

      EasyLoading.dismiss();
      return null; // ✅ success
    } on FirebaseAuthException catch (e) {
      EasyLoading.dismiss();
      switch (e.code) {
        case "invalid-email":
          return "The email address is badly formatted.";
        case "user-disabled":
          return "This user account has been disabled.";
        case "user-not-found":
          return "No account found with this email.";
        case "wrong-password":
          return "Incorrect password. Please try again.";
        default:
          return "Login failed: ${e.message}";
      }
    } catch (e) {
      EasyLoading.dismiss();
      return "An error occurred during login.";
    }
  }

  // ✅ LOGOUT
  Future<void> signOut() async {
    final user = _auth.currentUser;
    if (user != null) {
      for (final provider in user.providerData) {
        if (provider.providerId == 'google.com') {
          await GoogleSignIn.instance.signOut();
          break;
        }
      }
      await _auth.signOut();
      Get.offAllNamed("/login");
    }
  }

  // ✅ RESET PASSWORD
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      EasyLoading.show(status: "Sending reset link...");
      await _auth.sendPasswordResetEmail(email: email);
      EasyLoading.dismiss();

      // Pehle snackbar show karo
      showSnackBar(
        "Password Reset Email Sent",
        "Please check your inbox to reset your password.",
        AppColors.primary,
      );

      // Thoda delay karke back jao (snackbar ko dikhne ka time milega)
      Future.delayed(const Duration(seconds: 2), () {
        Get.offNamed("/login");
      });
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar("Error", "Failed to send reset email", Colors.red);
    }
  }


  // ✅ Check user login status
  bool isLogin() => _auth.currentUser != null;
}
