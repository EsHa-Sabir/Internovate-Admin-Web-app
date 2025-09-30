import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../models/banner/banner_model.dart';
import '../../services/cloudinary/cloudinary_service.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
// Apna naya helper import karein

class BannerController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CloudinaryService _cloudinary = CloudinaryService();
  final ImagePicker _picker = ImagePicker();

  var banners = <BannerModel>[].obs;
  var isLoading = true.obs;
  Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchBanners();
  }

  Future<void> fetchBanners() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection('banners').orderBy('createdAt', descending: true).get();
      banners.value = snapshot.docs.map((doc) {
        return BannerModel.fromJson(doc.data()..['bannerId'] = doc.id);
      }).toList();
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch banners: $e', Colors.red);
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

  Future<void> addBanner(String title, String description) async {
    if (selectedImage.value == null) {
      showSnackBar("Error", "Please select an image for the banner.", Colors.red);
      return;
    }
    try {
     EasyLoading.show(status: "Please Wait..");
      final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "banners");
      if (uploadResult == null) { Get.back(); return; }

      DocumentReference docRef = _db.collection('banners').doc();
      BannerModel newBanner = BannerModel(
        bannerId: docRef.id,
        title: title,
        description: description,
        bannerImage: uploadResult['url']!,
        bannerPublicId: uploadResult['public_id']!,
        createdAt: Timestamp.now(),
      );
      await docRef.set(newBanner.toJson());

      await fetchBanners(); // List ko refresh karein
    EasyLoading.dismiss();
      Get.back(); // Add screen se wapis jayein
      showSnackBar('Success', 'Banner added successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to add banner: $e', Colors.red);
    }
  }

  Future<void> updateBanner(BannerModel existingBanner, String newTitle, String newDescription) async {
    try {
      EasyLoading.show(status: "Please Wait..");

      String imageUrl = existingBanner.bannerImage;
      String publicId = existingBanner.bannerPublicId;

      if (selectedImage.value != null) {
        await _cloudinary.deleteImage(publicId);
        final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "banners");
        if (uploadResult == null) { Get.back(); return; }
        imageUrl = uploadResult['url']!;
        publicId = uploadResult['public_id']!;
      }

      BannerModel updatedBanner = BannerModel(
        bannerId: existingBanner.bannerId,
        title: newTitle,
        description: newDescription,
        bannerImage: imageUrl,
        bannerPublicId: publicId,
        createdAt: existingBanner.createdAt,
      );

      await _db.collection('banners').doc(existingBanner.bannerId).update(updatedBanner.toJson());
      await fetchBanners();
      EasyLoading.dismiss();
      Get.back(); // Edit screen se wapis jayein
      showSnackBar('Success', 'Banner updated successfully!', Colors.green);
    } catch(e) {
      EasyLoading.dismiss(); // Loading dialog band karein
      showSnackBar('Error', 'Failed to update banner: $e', Colors.red);
    }
  }

  Future<void> deleteBanner(BannerModel banner) async {
    try {
      EasyLoading.show(status: "Loading..");
      await _cloudinary.deleteImage(banner.bannerPublicId);
      await _db.collection('banners').doc(banner.bannerId).delete();

      banners.removeWhere((b) => b.bannerId == banner.bannerId);
      EasyLoading.dismiss();; // Loading dialog band karein
      showSnackBar('Success', 'Banner deleted successfully.', Colors.green);
    } catch(e) {
      EasyLoading.dismiss();// Loading dialog band karein
      showSnackBar('Error', 'Failed to delete banner: $e', Colors.red);
    }
  }
}