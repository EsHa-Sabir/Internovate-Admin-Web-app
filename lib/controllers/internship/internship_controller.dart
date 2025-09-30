import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internovate_admin_panel/models/internship/internship_model.dart';
import 'package:internovate_admin_panel/services/cloudinary/cloudinary_service.dart';
import 'package:internovate_admin_panel/utils/helpers/widgets/snackbar_widget.dart';

class InternshipController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CloudinaryService _cloudinary = CloudinaryService();
  final ImagePicker _picker = ImagePicker();
  final String categoryId;

  InternshipController(this.categoryId); // Category ID constructor se lenge

  var internships = <InternshipModel>[].obs;
  var isLoading = true.obs;
  Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchInternships();
  }

  Future<void> fetchInternships() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection('internships')
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('createdAt', descending: true)
          .get();
      internships.value = snapshot.docs.map((doc) => InternshipModel.fromJson(doc.data()..['internshipId'] = doc.id)).toList();
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch internships: $e', Colors.red);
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

  Future<void> addInternship(Map<String, dynamic> data) async {
    try {
     EasyLoading.show(status: "Adding..");
      String? imageUrl, publicId;
      if (selectedImage.value != null) {
        final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "internships");
        if (uploadResult == null) { Get.back(); return; }
        imageUrl = uploadResult['url'];
        publicId = uploadResult['public_id'];
      }

      DocumentReference docRef = _db.collection('internships').doc();
      data['internshipId'] = docRef.id;
      data['internshipImage'] = imageUrl;
      data['internshipImagePublicId'] = publicId;
      data['createdAt'] = Timestamp.now();

      await docRef.set(data);

      await fetchInternships();
     EasyLoading.dismiss();
      Get.back(); // Screen
      showSnackBar('Success', 'Internship added successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to add internship: $e', Colors.red);
    }
  }

  Future<void> updateInternship(String id, Map<String, dynamic> data, String? oldPublicId) async {
    try {
     EasyLoading.show(status: "Updating..");
      if (selectedImage.value != null) {
        if(oldPublicId != null && oldPublicId.isNotEmpty) await _cloudinary.deleteImage(oldPublicId);
        final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "internships");
        if (uploadResult == null) { Get.back(); return; }
        data['internshipImage'] = uploadResult['url'];
        data['internshipImagePublicId'] = uploadResult['public_id'];
      }

      await _db.collection('internships').doc(id).update(data);

      await fetchInternships();
      EasyLoading.dismiss();
    Get.back();
      showSnackBar('Success', 'Internship updated successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to update internship: $e', Colors.red);
    }
  }

  Future<void> deleteInternship(InternshipModel internship) async {
    try {
      EasyLoading.show(status: "Deleting..");
      if(internship.internshipImagePublicId != null && internship.internshipImagePublicId!.isNotEmpty) {
        await _cloudinary.deleteImage(internship.internshipImagePublicId!);
      }
      await _db.collection('internships').doc(internship.internshipId).delete();
      internships.removeWhere((i) => i.internshipId == internship.internshipId);
      EasyLoading.dismiss();
      showSnackBar('Success', 'Internship deleted.', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to delete internship: $e', Colors.red);
    }
  }
}