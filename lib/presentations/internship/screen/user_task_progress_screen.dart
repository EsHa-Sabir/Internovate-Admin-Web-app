import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../controllers/internship/user_task_progress_controller.dart';
import '../../../models/internship/internship_application_model.dart';
import '../../../models/internship/internship_task_model.dart';
import '../../../models/internship/user_task_status_model.dart';
import '../../../utils/helpers/widgets/snackbar_widget.dart';

class UserTaskProgressScreen extends StatelessWidget {
  final InternshipApplicationModel application;
  const UserTaskProgressScreen({Key? key, required this.application}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserTaskProgressController(
      userId: application.userId,
      internshipId: application.internshipId,
    ), tag: application.applicationId);

    return Scaffold(
      appBar: AppBar(
        title: Text("Task Progress: ${application.name}"),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (controller.allTasks.isEmpty) {
          return const Center(child: Text("No tasks assigned to this internship yet."));
        }
        return Column(
          children: [
            _buildProgressBar(controller),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.allTasks.length,
                itemBuilder: (context, index) {
                  final task = controller.allTasks[index];
                  final taskStatus = controller.userTaskStatuses[task.taskId];
                  return _TaskCard(task: task, taskStatus: taskStatus, controller: controller);
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildProgressBar(UserTaskProgressController controller) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "${(controller.progress.value * 100).toStringAsFixed(0)}% Completed",
              style: Get.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              color: AppColors.primary,
              value: controller.progress.value,
              minHeight: 12,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: AppColors.darkGrey,
            ),
          ],
        ),
      ),
    );
  }
}

// Naya professional task card
class _TaskCard extends StatelessWidget {
  final InternshipTaskModel task;
  final UserTaskStatusModel? taskStatus;
  final UserTaskProgressController controller;

  const _TaskCard({
    required this.task,
    required this.taskStatus,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSubmitted = taskStatus != null;
    final bool isCompleted = taskStatus?.isCompleted ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Header
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isCompleted ? AppColors.primary : (isSubmitted ? Colors.orangeAccent : AppColors.darkGrey),
                  child: Icon(isCompleted ? Icons.check : (isSubmitted ? Icons.pending_actions : Icons.hourglass_bottom), color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(task.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const Divider(height: 24),

            // Task Description
            Text(task.description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.hintColor)),

            // Submission Links (agar hain toh)
            if (isSubmitted) ...[
              const Divider(height: 24),
              _buildSectionTitle("Submissions"),
              const SizedBox(height: 8),
              if (taskStatus!.linkedInPostUrl == null && taskStatus!.gitHubRepoUrl == null)
                const Text("No links submitted.", style: TextStyle(color: AppColors.hintColor)),
              Wrap(
                spacing: 8,
                children: [
                  if (taskStatus?.linkedInPostUrl != null && taskStatus!.linkedInPostUrl!.isNotEmpty)
                    _buildLinkButton(
                      "LinkedIn", Icons.link, taskStatus!.linkedInPostUrl!,
                    ),
                  if (taskStatus!.gitHubRepoUrl != null && taskStatus!.gitHubRepoUrl!.isNotEmpty)
                    _buildLinkButton(
                      "GitHub", Icons.code, taskStatus!.gitHubRepoUrl!,
                    ),
                  if (taskStatus!.deploymentUrl != null && taskStatus!.deploymentUrl!.isNotEmpty)
                    _buildLinkButton(
                      "Live URL", Icons.public, taskStatus!.deploymentUrl!,
                    ),
                ],
              )
            ],

            // Admin Actions
            if(isSubmitted) ...[
              const Divider(height: 24),
              _buildSectionTitle("Admin Verification"),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isCompleted ? "Status: Verified" : "Status: Pending Verification", style: TextStyle(color: isCompleted ? AppColors.primary : Colors.orangeAccent)),
                  ElevatedButton(
                    onPressed: () {
                      controller.toggleTaskCompletion(task.taskId, isCompleted);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCompleted ? Colors.redAccent : AppColors.primary,
                    ),
                    child: Text(isCompleted ? "Mark as Incomplete" : "Mark as Complete"),
                  )
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary));
  }

  Widget _buildLinkButton(String label, IconData icon, String url) {
    return ActionChip(
      avatar: Icon(icon, size: 16,color: AppColors.primary,),
      label: Text(label),
      onPressed: () async {
        if (!await launchUrl(Uri.parse(url))) {
          showSnackBar("Error", "Could not open link: $url", Colors.red);
        }
      },
    );
  }
}