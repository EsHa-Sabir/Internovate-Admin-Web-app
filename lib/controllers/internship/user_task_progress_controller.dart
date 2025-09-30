import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/models/internship/internship_task_model.dart';

import '../../models/internship/user_task_status_model.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart';


class UserTaskProgressController extends GetxController {
  final String userId;
  final String internshipId;
  UserTaskProgressController({required this.userId, required this.internshipId});

  final _db = FirebaseFirestore.instance;
  var isLoading = true.obs;
  var allTasks = <InternshipTaskModel>[].obs;
  var userTaskStatuses = <String, UserTaskStatusModel>{}.obs; // taskId -> status model
  var progress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      // Step 1: Fetch all tasks for the internship
      final tasksSnapshot = await _db.collection('internshipTasks').where('internshipId', isEqualTo: internshipId).get();
      allTasks.value = tasksSnapshot.docs.map((doc) => InternshipTaskModel.fromJson(doc.data(), doc.id)).toList();

      // Step 2: Fetch user's status for these tasks
      if (allTasks.isNotEmpty) {
        final statusSnapshot = await _db.collection('userTaskStatus')
            .where('userId', isEqualTo: userId)
            .where('internshipId', isEqualTo: internshipId)
            .get();

        userTaskStatuses.clear();
        for (var doc in statusSnapshot.docs) {
          final status = UserTaskStatusModel.fromJson(doc.data());
          userTaskStatuses[status.taskId] = status;
        }
        _calculateProgress();
      }
    } finally {
      isLoading.value = false;
    }
  }

  void _calculateProgress() {
    if (allTasks.isNotEmpty) {
      int completedCount = userTaskStatuses.values.where((s) => s.isCompleted).length;
      progress.value = completedCount / allTasks.length;
    }
  }

  // --- NAYA FUNCTION: Admin ke liye task ka status update karna ---
  Future<void> toggleTaskCompletion(String taskId, bool currentStatus) async {
    try {
      EasyLoading.show(status: 'Updating...');

      // Sahi document dhoondein
      final querySnapshot = await _db.collection('userTaskStatus')
          .where('userId', isEqualTo: userId)
          .where('taskId', isEqualTo: taskId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docId = querySnapshot.docs.first.id;
        await _db.collection('userTaskStatus').doc(docId).update({'isCompleted': !currentStatus});

        // Local state ko update karein
        userTaskStatuses[taskId]?.isCompleted = !currentStatus;
        userTaskStatuses.refresh();
        _calculateProgress(); // Progress dobara calculate karein
        showSnackBar('Success', 'Task status updated!', Colors.green);
      } else {
        showSnackBar('Error', 'Task submission not found.', Colors.red);
      }
    } catch (e) {
      showSnackBar('Error', 'Failed to update task status: $e', Colors.red);
    } finally {
      EasyLoading.dismiss();
    }
  }
}