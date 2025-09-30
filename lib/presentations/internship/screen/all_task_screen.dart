import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/controllers/internship/task_controller.dart';
import 'package:internovate_admin_panel/models/internship/internship_model.dart';

import '../../../config/colors/app_colors.dart';
import '../../../utils/helpers/widgets/confirmation_dialog.dart';
import 'add_edit_task_screen.dart';

class AllTasksScreen extends StatelessWidget {
  final InternshipModel internship;
  const AllTasksScreen({Key? key, required this.internship}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Har internship ke liye alag controller instance banayein
    final TaskController controller = Get.put(TaskController(internship.internshipId), tag: internship.internshipId);
    print(internship.internshipId);

    return Scaffold(
      appBar: AppBar(
        title: Text("Tasks for ${internship.internshipName}"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryColor.withOpacity(0.2),
                foregroundColor: AppColors.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add, size: 20, color: AppColors.primaryColor),
              label: const Text("Add New",
                  style: TextStyle(color: AppColors.textColor)),
              onPressed: () => Get.to(
                    () =>AddEditTaskScreen(internshipId: internship.internshipId),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (controller.tasks.isEmpty) {
          return const Center(child: Text("No tasks found for this internship."));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.tasks.length,
          itemBuilder: (context, index) {
            final task = controller.tasks[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                leading: CircleAvatar(child: Text('${index + 1}'),backgroundColor: AppColors.primary,),
                title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.green),
                      onPressed: () => Get.to(() => AddEditTaskScreen(internshipId: internship.internshipId, task: task)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                      onPressed: () => showDeleteConfirmationDialog(
                        title: 'Delete Task',
                        middleText: 'Are you sure to delete "${task.title}"?',
                        onConfirm: () {
                          controller.deleteTask(task.taskId);
                          Get.back();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}