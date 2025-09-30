import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart'; // Signature ke liye
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import '../../api_key.dart';
import '../../models/user/user_model.dart';
import '../../utils/helpers/widgets/confirmation_dialog.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart' show showSnackBar; // Apna UserModel import karein

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Rx<UserModel?> admin = Rx<UserModel?>(null);
  RxBool isLoading = true.obs;
  RxBool isUpdating = false.obs;

  final ImagePicker _picker = ImagePicker();
  Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);

  // Controllers ko yahan manage karein
  late TextEditingController nameC, phoneC, bioC, experienceC;


  // --- ⚠️ IMPORTANT: Apni Cloudinary details yahan daalein ---
  // Production app mein API Key aur Secret hamesha server par hone chahiye, app mein nahi.
  final String _cloudinaryCloudName = cloudinaryCloudName;
  final String _cloudinaryUploadPreset = cloudinaryUploadPreset;
  final String _cloudinaryApiKey = cloudinaryApiKey;
  final String _cloudinaryApiSecret = cloudinaryApiSecret; // ⚠️ PRODUCTION APP KE LIYE NAHI
  // -------------------------------------------------------------------


  @override
  void onInit() {
    super.onInit();
    nameC = TextEditingController();
    phoneC = TextEditingController();
    bioC = TextEditingController();
    experienceC = TextEditingController();

    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        fetchAdminDetails();
      } else {
        admin.value = null;
        Get.offAllNamed('/login');
      }
    });
  }

  @override
  void onClose() {
    nameC.dispose();
    phoneC.dispose();
    bioC.dispose();
    experienceC.dispose();
    super.onClose();
  }

  Future<void> fetchAdminDetails() async {
    final User? currentUser = _auth.currentUser;
    if (currentUser != null) {
      try {
        isLoading.value = true;
        final doc = await _firestore.collection('users').doc(currentUser.uid).get();
        if (doc.exists && doc.data()?['isAdmin'] == true) {
          admin.value = UserModel.fromJson(doc.data()!);
          // Data fetch hone ke baad controllers mein text set karein
          nameC.text = admin.value!.username;
          phoneC.text = admin.value!.phone;
          bioC.text = admin.value!.about ?? '';
          experienceC.text = admin.value!.experience ?? '';
        } else {
          showSnackBar('Access Denied', 'You are not an authorized admin.', Colors.red);
          await logout();
        }
      } catch (e) {
        showSnackBar('Error', 'Failed to fetch admin details: $e', Colors.red);
      } finally {
        isLoading.value = false;
      }
    } else {
      isLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      selectedImage.value = await image.readAsBytes();
    }
  }

  // --- YAHAN CHANGE HAI ---
  // updateAdminProfile ab controller se text lega, isliye arguments nahi hain
  Future<void> updateAdminProfile() async {
    if (admin.value == null) return;

    try {
      isUpdating.value = true;
      EasyLoading.show(status: 'Updating...');
      String? imageUrl = admin.value!.imageUrl;
      String? publicId = admin.value!.imagePublicId;

      if (selectedImage.value != null) {
        if (publicId != null && publicId.isNotEmpty) await _deleteImageFromCloudinary(publicId);
        final uploadResult = await _uploadImageToCloudinary(selectedImage.value!);
        if (uploadResult != null) {
          imageUrl = uploadResult['url'];
          publicId = uploadResult['public_id'];
        } else {
          isUpdating.value = false;
          EasyLoading.dismiss();
          return;
        }
      }

      Map<String, dynamic> updatedData = {
        'username': nameC.text, // Controller se text lein
        'phone': phoneC.text,   // Controller se text lein
        'about': bioC.text,     // Controller se text lein
        'experience': experienceC.text, // Controller se text lein
        'imageUrl': imageUrl,
        'imagePublicId': publicId,
      };
      await _firestore.collection('users').doc(admin.value!.userId).update(updatedData);

      admin.value = admin.value!.copyWith(
        username: nameC.text,
        phone: phoneC.text,
        about: bioC.text,
        experience: experienceC.text,
        imageUrl: () => imageUrl,
        imagePublicId: () => publicId,
      );

      selectedImage.value = null;
      EasyLoading.dismiss();
      Get.back();
      showSnackBar('Success', 'Profile updated successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to update profile: $e', Colors.red);
    } finally {
      isUpdating.value = false;
    }
  }


  Future<void> removeProfileImage() async {
    if (admin.value?.imagePublicId == null || admin.value!.imagePublicId!.isEmpty) {
      showSnackBar('Info', 'No profile image to remove.', Colors.blueAccent);
      return;
    }
    showDeleteConfirmationDialog(
      title: "Remove Image?",
      middleText: "Are you sure you want to remove your profile image?",
      onConfirm: () async {
        Get.back();
        EasyLoading.show(status: 'Removing...');
        try {
          await _deleteImageFromCloudinary(admin.value!.imagePublicId!);
          await _firestore.collection('users').doc(admin.value!.userId).update({'imageUrl': null, 'imagePublicId': null});

          // --- YAHAN BHI CHANGE HAI ---
          // Ab hum function pass kar rahe hain jo null return karega
          admin.value = admin.value!.copyWith(
              imageUrl: () => null,
              imagePublicId: () => null
          );

          EasyLoading.dismiss();
          showSnackBar('Success', 'Profile image removed.', Colors.green);
        } catch (e) {
          EasyLoading.dismiss();
          showSnackBar('Error', 'Failed to remove image: $e', Colors.red);
        }
      },
    );
  }
  // Gallery se image pick karne ka function

  // Nayi image Cloudinary par upload karne ka function
  Future<Map<String, String>?> _uploadImageToCloudinary(Uint8List imageData) async {
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload");
    try {
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = _cloudinaryUploadPreset
        ..files.add(http.MultipartFile.fromBytes('file', imageData, filename: 'profile-image.jpg'));

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final decodedData = json.decode(responseData);
        return {'url': decodedData['secure_url'], 'public_id': decodedData['public_id']};
      } else {
        Get.snackbar('Upload Error', 'Image upload failed. Status code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      Get.snackbar('Upload Error', 'Failed to upload image: $e');
      return null;
    }
  }

  // Purani image ko Cloudinary se delete karne ka function
  Future<bool> _deleteImageFromCloudinary(String publicId) async {
    // ⚠️ Security Warning: Deletion on client-side is not recommended for production.
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/destroy");
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final stringToSign = "public_id=$publicId&timestamp=$timestamp$_cloudinaryApiSecret";
      final signature = sha1.convert(utf8.encode(stringToSign)).toString();

      final response = await http.post(
        url,
        body: {
          'public_id': publicId,
          'api_key': _cloudinaryApiKey,
          'timestamp': timestamp.toString(),
          'signature': signature,
        },
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        return result['result'] == 'ok';
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Complete profile update logic
  // ... AuthController ka baaki saara code waisa hi rahega ...

  // Complete profile update logic
  // ... AuthController ka baaki saara code waisa hi rahega ...


  Future<void> logout() async {
    await _auth.signOut();
    Get.offAllNamed('/login');
  }
}