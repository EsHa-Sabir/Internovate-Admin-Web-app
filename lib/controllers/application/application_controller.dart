import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart'; // <-- Naya Import
import 'package:get/get.dart';
import 'package:internovate_admin_panel/models/internship/internship_application_model.dart';
import 'package:internovate_admin_panel/services/cloudinary/cloudinary_service.dart';
import 'package:internovate_admin_panel/utils/helpers/widgets/snackbar_widget.dart';

class ApplicationsController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CloudinaryService _cloudinary = CloudinaryService();

  var isLoading = true.obs;
  var allApplications = <InternshipApplicationModel>[].obs;
  var filteredApplications = <InternshipApplicationModel>[].obs;

  var searchQuery = ''.obs;
  var selectedStatus = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchApplications();
  }

  Future<void> fetchApplications() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection("internshipApplications").orderBy('appliedAt', descending: true).get();
      allApplications.value = snapshot.docs.map((doc) => InternshipApplicationModel.fromJson(doc.data()..['applicationId'] = doc.id)).toList();
      _applyFilters();
    } catch (e) {
      showSnackBar('Error', "Failed to fetch applications: $e", Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    _applyFilters();
  }

  void _applyFilters() {
    List<InternshipApplicationModel> temp = List.from(allApplications);
    if (selectedStatus.value != 'All') {
      temp = temp.where((app) => app.status == selectedStatus.value).toList();
    }
    if (searchQuery.value.isNotEmpty) {
      temp = temp.where((app) =>
      app.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          app.internshipName.toLowerCase().contains(searchQuery.value.toLowerCase())).toList();
    }
    filteredApplications.value = temp;
  }

  Future<void> updateApplicationStatus(String applicationId, String newStatus, {DateTime? startDate, DateTime? endDate}) async {
    try {
      // Is function mein bhi hum EasyLoading istemal kar sakte hain
      EasyLoading.show(status: 'Updating...');
      Map<String, dynamic> updateData = {'status': newStatus};

      if (newStatus == 'ongoing' || newStatus == 'verified') {
        updateData['acceptedAt'] = Timestamp.now();
        if (startDate != null) updateData['internshipStartDate'] = Timestamp.fromDate(startDate);
        if (endDate != null) updateData['internshipEndDate'] = Timestamp.fromDate(endDate);
      }

      await _db.collection("internshipApplications").doc(applicationId).update(updateData);

      // Local list ko refresh karein
      int index = allApplications.indexWhere((app) => app.applicationId == applicationId);
      if (index != -1) {
        allApplications[index] = allApplications[index].copyWith(
          status: newStatus,
          acceptedAt: () => newStatus == 'ongoing' || newStatus == 'verified' ? Timestamp.now() : allApplications[index].acceptedAt,
          internshipStartDate: () => startDate != null ? Timestamp.fromDate(startDate) : allApplications[index].internshipStartDate,
          internshipEndDate: () => endDate != null ? Timestamp.fromDate(endDate) : allApplications[index].internshipEndDate,
        );
        _applyFilters(); // Filters dobara apply karein taake UI update ho
      }
      EasyLoading.dismiss();
      showSnackBar('Success', "Application has been updated.", Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', "Failed to update status: $e", Colors.red);
    }
  }

  Future<void> deleteApplication(InternshipApplicationModel application) async {
    try {
      // --- YAHAN CHANGE HAI ---
      // Get.dialog ki jagah EasyLoading istemal karein
      EasyLoading.show(status: 'Deleting...');

      // Delete resume and payment receipt from Cloudinary
      if (application.resumePublicId != null && application.resumePublicId!.isNotEmpty) {
        await _cloudinary.deleteImage(application.resumePublicId!);
      }
      if (application.paymentReceiptPublicId != null && application.paymentReceiptPublicId!.isNotEmpty) {
        await _cloudinary.deleteImage(application.paymentReceiptPublicId!);
      }

      // Delete document from Firestore
      await _db.collection("internshipApplications").doc(application.applicationId).delete();

      allApplications.removeWhere((app) => app.applicationId == application.applicationId);
      _applyFilters();

      // --- YAHAN CHANGE HAI ---
      // Get.back() ki jagah EasyLoading.dismiss() istemal karein
      EasyLoading.dismiss();
      showSnackBar('Success', 'Application deleted successfully.', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to delete application: $e', Colors.red);
    }
  }
}