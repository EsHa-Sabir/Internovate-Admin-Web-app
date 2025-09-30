import 'dart:typed_data';

import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../models/hackathons/hackathon_model.dart';
import '../../services/cloudinary/cloudinary_service.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';


class HackathonController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CloudinaryService _cloudinary = CloudinaryService();
  final ImagePicker _picker = ImagePicker();

  var hackathons = <Hackathon>[].obs;
  var isLoading = true.obs;
  Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchHackathons();
  }

  Future<void> fetchHackathons() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection('hackathons').orderBy('startDate', descending: true).get();
      hackathons.value = snapshot.docs.map((doc) => Hackathon.fromFirestore(doc)).toList();
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch hackathons: $e', Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image != null) {
      selectedImage.value = await image.readAsBytes();
    }
  }


  // --- ADD HACKATHON (Updated) ---
  Future<void> addHackathon(Map<String, dynamic> hackathonData) async {
    // ... image check waisa hi rahega ...
    try {

      EasyLoading.show(status: 'Loading...');

      final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "hackathons");
      if (uploadResult == null) { Get.back(); return; }

      hackathonData['imageUrl'] = uploadResult['url'];
      hackathonData['publicId'] = uploadResult['public_id'];

      // Status ko Firestore mein save nahi karna, kyunke woh hamesha calculate hoga
      // Lekin agar aap chahein to yahan add kar sakte hain:
      // hackathonData['status'] = 'Upcoming';

      await _db.collection('hackathons').add(hackathonData);

      await fetchHackathons();
     EasyLoading.dismiss();
      Get.back(); // Add/Edit Screen
      showSnackBar('Success', 'Hackathon added successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to add hackathon: $e', Colors.red);
    }
  }

  // --- UPDATE HACKATHON (Updated) ---
  Future<void> updateHackathon(String id, Map<String, dynamic> hackathonData, String oldPublicId) async {
    try {
    EasyLoading.show(status: "Loading..");
      if (selectedImage.value != null) {
        if(oldPublicId.isNotEmpty) await _cloudinary.deleteImage(oldPublicId);

        final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "hackathons");
        if (uploadResult == null) { Get.back(); return; }
        hackathonData['imageUrl'] = uploadResult['url'];
        hackathonData['publicId'] = uploadResult['public_id'];
      }

      await _db.collection('hackathons').doc(id).update(hackathonData);

      await fetchHackathons();
     EasyLoading.dismiss();
      Get.back(); // Add/Edit Screen
      showSnackBar('Success', 'Hackathon updated successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to update hackathon: $e', Colors.red);
    }
  }
  Future<void> deleteHackathon(Hackathon hackathon) async {
    try {
    EasyLoading.show(status: "Loading..");
      if (hackathon.publicId.isNotEmpty) {
        await _cloudinary.deleteImage(hackathon.publicId);
      }
      await _db.collection('hackathons').doc(hackathon.id).delete();
      hackathons.removeWhere((h) => h.id == hackathon.id);
    EasyLoading.dismiss();
      showSnackBar('Success', 'Hackathon deleted successfully.', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to delete hackathon: $e', Colors.red);
    }
  }
}