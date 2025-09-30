import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/colors/app_colors.dart';

void showDeleteConfirmationDialog({
  required String title,
  required String middleText,
  required VoidCallback onConfirm,
}) {
  Get.dialog(
    AlertDialog(
      backgroundColor: AppColors.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      icon: const Icon(
        Icons.warning_amber_rounded,
        color: Colors.orangeAccent,
        size: 48,
      ),
      title: Text(title, style: Get.textTheme.titleLarge),
      content: Text(middleText, style: Get.textTheme.bodyMedium?.copyWith(color: AppColors.hintColor)),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      actions: [
        // Cancel Button
        OutlinedButton(
          onPressed: () => Get.back(),
          child: const Text("Cancel",style: TextStyle(color: Colors.white),),
        ),
        const SizedBox(width: 12),
        // Delete Button (Destructive Action)
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: onConfirm,
          child: const Text("Delete"),
        ),
      ],
    ),
  );
}