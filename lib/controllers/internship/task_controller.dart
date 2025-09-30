import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/models/internship/internship_task_model.dart';

import '../../utils/helpers/widgets/snackbar_widget.dart';

class TaskController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String internshipId;

  TaskController(this.internshipId);

  var tasks = <InternshipTaskModel>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection('internshipTasks')
          .where('internshipId', isEqualTo: internshipId)
          .orderBy('createdAt', descending: true)
          .get();
      tasks.value = snapshot.docs.map((doc) => InternshipTaskModel.fromJson(doc.data(), doc.id)).toList();
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch tasks: $e', Colors.red);
      print('Error fetching tasks: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addTask(String title, String description) async {
    try {
      EasyLoading.show(status: 'Saving...');
      DocumentReference docRef = _db.collection('internshipTasks').doc();
      InternshipTaskModel newTask = InternshipTaskModel(
        taskId: docRef.id,
        internshipId: internshipId,
        title: title,
        description: description,
        createdAt: Timestamp.now(),
      );
      await docRef.set(newTask.toJson());
      await fetchTasks();
      EasyLoading.dismiss();
      Get.back(); // Form screen se wapis
      showSnackBar('Success', 'Task added successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to add task: $e', Colors.red);
    }
  }

  Future<void> updateTask(String taskId, String newTitle, String newDescription) async {
    try {
      EasyLoading.show(status: 'Updating...');
      await _db.collection('internshipTasks').doc(taskId).update({
        'title': newTitle,
        'description': newDescription,
      });
      await fetchTasks();
      EasyLoading.dismiss();
      Get.back(); // Form screen se wapis
      showSnackBar('Success', 'Task updated successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to update task: $e', Colors.red);
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      EasyLoading.show(status: 'Deleting...');
      await _db.collection('internshipTasks').doc(taskId).delete();
      tasks.removeWhere((task) => task.taskId == taskId);
      EasyLoading.dismiss();
      showSnackBar('Success', 'Task deleted.', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to delete task: $e', Colors.red);
    }
  }
}