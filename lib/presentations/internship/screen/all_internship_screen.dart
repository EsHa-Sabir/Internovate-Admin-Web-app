import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/controllers/internship/internship_controller.dart';
import 'package:internovate_admin_panel/models/internship/internship_category_model.dart';
import 'package:internovate_admin_panel/utils/helpers/widgets/confirmation_dialog.dart';
import 'add_edit_intership_screen.dart';
import 'all_task_screen.dart';
import '../../../config/colors/app_colors.dart';

class AllInternshipsScreen extends StatelessWidget {
  final InternshipCategoryModel category;
  const AllInternshipsScreen({Key? key, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final InternshipController controller = Get.put(
      InternshipController(category.categoryId),
      tag: category.categoryId,
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.cardColor,
        elevation: 0,
        title: Text(
          category.categoryName,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: AppColors.textColor,
          ),
        ),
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
                    () => AddEditInternshipScreen(category: category),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CupertinoActivityIndicator(color: AppColors.primaryColor));
        }
        if (controller.internships.isEmpty) {
          return const Center(
            child: Text(
              "No internships found in this category.",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.hintColor,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.internships.length,
          itemBuilder: (context, index) {
            final internship = controller.internships[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: AppColors.cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  children: [
                    // Internship Image
                    if (internship.internshipImage != null)
                      CachedNetworkImage(
                        imageUrl: internship.internshipImage!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                        const CupertinoActivityIndicator(color: AppColors.primaryColor),
                        errorWidget: (context, url, error) =>
                        const Icon(Icons.broken_image, size: 40, color: AppColors.hintColor),
                      )
                    else
                      Container(
                        width: 100,
                        height: 100,
                        color: AppColors.darkGrey,
                        child: const Icon(Icons.image_not_supported,
                            size: 40, color: AppColors.hintColor),
                      ),

                    // Internship Info
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              internship.internshipName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.textColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Duration: ${internship.duration} | Location: ${internship.location}",
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.hintColor,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.primaryColor),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                foregroundColor: AppColors.primary,
                              ),
                              onPressed: () {
                                Get.to(() => AllTasksScreen(internship: internship));
                              },
                              child: const Text("Manage Tasks"),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Actions (Edit/Delete)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: "Edit",
                            icon: const Icon(Icons.edit_outlined, color: AppColors.primaryLight),
                            onPressed: () => Get.to(
                                  () => AddEditInternshipScreen(
                                category: category,
                                internship: internship,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: "Delete",
                            icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                            onPressed: () => showDeleteConfirmationDialog(
                              title: 'Delete Internship',
                              middleText:
                              'Are you sure to delete "${internship.internshipName}"?',
                              onConfirm: () {
                                controller.deleteInternship(internship);
                                Get.back();
                              },
                            ),
                          ),
                        ],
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
