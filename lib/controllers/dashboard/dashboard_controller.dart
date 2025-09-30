import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../config/colors/app_colors.dart';
import '../../models/internship/internship_application_model.dart';


class DashboardController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Live Stats ---
  var totalInternships = 0.obs;
  var pendingApplications = 0.obs;
  var totalHackathons = 0.obs;
  var totalUsers = 0.obs;
  var isLoading = true.obs;

  // --- Chart Data ---
  var chartData = <BarChartGroupData>[].obs;
  var chartBottomTitles = <String>[].obs;

  // --- Recent Applications ---
  var recentApplications = <InternshipApplicationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;

      // --- Fetching Stats ---
      // 1. Internships Count
      final internshipSnapshot = await _db.collection("internships").count().get();
      totalInternships.value = internshipSnapshot.count!;

      // 2. Pending Applications Count
      final pendingAppSnapshot = await _db
          .collection("internshipApplications")
          .where('status', isEqualTo: 'payment_pending')
          .count()
          .get();
      pendingApplications.value = pendingAppSnapshot.count!;

      // 3. Hackathons Count
      final hackathonSnapshot = await _db.collection("hackathons").count().get();
      totalHackathons.value = hackathonSnapshot.count!;

      // 4. Total Users (non-admins)
      final usersSnapshot = await _db.collection("users").where('isAdmin', isEqualTo: false).count().get();
      totalUsers.value = usersSnapshot.count!;

      // --- Fetch Recent Applications ---
      final recentAppDocs = await _db.collection("internshipApplications").orderBy('appliedAt', descending: true).limit(5).get();
      recentApplications.value = recentAppDocs.docs.map((doc) => InternshipApplicationModel.fromJson(doc.data()..['applicationId'] = doc.id)).toList();

      // --- Prepare Chart Data ---
      await prepareWeeklyChartData();

    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> prepareWeeklyChartData() async {
    Map<int, double> weeklySummary = { for (int i = 0; i < 7; i++) i: 0 }; // 0 = Today, 1 = Yesterday, ...
    List<String> days = [];

    DateTime now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      DateTime day = now.subtract(Duration(days: i));
      days.add(DateFormat('EEE').format(day)); // Mon, Tue, etc.
    }
    chartBottomTitles.value = days.reversed.toList();

    // Fetch applications from the last 7 days
    DateTime sevenDaysAgo = now.subtract(const Duration(days: 7));
    QuerySnapshot snapshot = await _db
        .collection("internshipApplications")
        .where('appliedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(sevenDaysAgo))
        .get();

    for (var doc in snapshot.docs) {
      DateTime appliedDate = (doc['appliedAt'] as Timestamp).toDate();
      int diffInDays = now.difference(appliedDate).inDays;

      if (diffInDays < 7) {
        weeklySummary[diffInDays] = (weeklySummary[diffInDays] ?? 0) + 1;
      }
    }

    // Create chart groups from summary
    List<BarChartGroupData> generatedChartData = [];
    for(int i = 6; i >= 0; i--) { // Iterate backwards to match titles
      generatedChartData.add(
          BarChartGroupData(
              x: 6-i, // This should be 0, 1, 2, ...
              barRods: [BarChartRodData(toY: weeklySummary[i]!, color: AppColors.primary, width: 16, borderRadius: BorderRadius.circular(4))]
          )
      );
    }
    chartData.value = generatedChartData;
  }
}