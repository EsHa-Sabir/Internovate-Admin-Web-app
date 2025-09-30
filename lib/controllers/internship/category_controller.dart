import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internovate_admin_panel/models/internship/internship_category_model.dart';
import 'package:internovate_admin_panel/services/cloudinary/cloudinary_service.dart';
import 'package:internovate_admin_panel/utils/helpers/widgets/snackbar_widget.dart';

class CategoryController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CloudinaryService _cloudinary = CloudinaryService();
  final ImagePicker _picker = ImagePicker();

  var categories = <InternshipCategoryModel>[].obs;
  var isLoading = true.obs;
  Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection('internship_categories').orderBy('createdAt', descending: true).get();
      categories.value = snapshot.docs.map((doc) => InternshipCategoryModel.fromJson(doc.data()..['categoryId'] = doc.id)).toList();
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch categories: $e', Colors.red);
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

  Future<void> addCategory(String name) async {
    if (selectedImage.value == null) {
      showSnackBar("Error", "Please select an image for the category.", Colors.red);
      return;
    }
    try {
      EasyLoading.show(status: "Uploading...");

      final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "categories");
      if (uploadResult == null) {
        EasyLoading.dismiss();
        return;
      }

      DocumentReference docRef = _db.collection('internship_categories').doc();
      InternshipCategoryModel newCategory = InternshipCategoryModel(
        categoryId: docRef.id,
        categoryName: name,
        categoryImage: uploadResult['url']!,
        categoryImagePublicId: uploadResult['public_id']!,
        createdAt: Timestamp.now(),
      );
      await docRef.set(newCategory.toJson());

      await fetchCategories();
      EasyLoading.dismiss();
      Get.back(); // Add/Edit Screen se wapis jayein
      showSnackBar('Success', 'Category added successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to add category: $e', Colors.red);
    }
  }

  Future<void> updateCategory(InternshipCategoryModel existingCategory, String newName) async {
    try {
      EasyLoading.show(status: "Updating...");
      String imageUrl = existingCategory.categoryImage;
      String? publicId = existingCategory.categoryImagePublicId;

      if (selectedImage.value != null) {
        if (publicId != null && publicId.isNotEmpty) await _cloudinary.deleteImage(publicId);

        final uploadResult = await _cloudinary.uploadImage(selectedImage.value!, folder: "categories");
        if (uploadResult == null) {
          EasyLoading.dismiss();
          return;
        }
        imageUrl = uploadResult['url']!;
        publicId = uploadResult['public_id']!;
      }

      await _db.collection('internship_categories').doc(existingCategory.categoryId).update({
        'categoryName': newName,
        'categoryImage': imageUrl,
        'categoryImagePublicId': publicId,
      });

      await fetchCategories();
      EasyLoading.dismiss();
      Get.back(); // Screen se wapis jayein
      showSnackBar('Success', 'Category updated successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to update category: $e', Colors.red);
    }
  }

  // --- DELETE CATEGORY FUNCTION ---
  Future<void> deleteCategory(InternshipCategoryModel category) async {
    try {
      EasyLoading.show(status: "Deleting...");
      if (category.categoryImagePublicId != null && category.categoryImagePublicId!.isNotEmpty) {
        await _cloudinary.deleteImage(category.categoryImagePublicId!);
      }
      await _db.collection('internship_categories').doc(category.categoryId).delete();
      categories.removeWhere((c) => c.categoryId == category.categoryId);
      EasyLoading.dismiss();
      showSnackBar('Success', 'Category deleted successfully.', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to delete category: $e', Colors.red);
    }
  }
}