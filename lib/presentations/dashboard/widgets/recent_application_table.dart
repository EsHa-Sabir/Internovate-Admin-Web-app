import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../config/colors/app_colors.dart';
// Apna AppColors ka path check kar lein
import 'package:intl/intl.dart';

import '../../../models/internship/internship_application_model.dart'; // Apna model ka path check kar lein

class RecentApplicationsTable extends StatelessWidget {
  final List<InternshipApplicationModel> applications;
  const RecentApplicationsTable({Key? key, required this.applications}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Recent Applications",
            style: TextStyle(
                color: AppColors.textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            // FIX: DataTable ko SingleChildScrollView mein wrap karein
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, // Horizontal scrolling enable karein
              child: DataTable(
                columnSpacing: 20,
                horizontalMargin: 0,
                columns: const [
                  DataColumn(label: Text("Applicant Name", style: TextStyle(color: AppColors.hintColor))),
                  DataColumn(label: Text("Internship", style: TextStyle(color: AppColors.hintColor))),
                  DataColumn(label: Text("Date", style: TextStyle(color: AppColors.hintColor))),
                  DataColumn(label: Text("Status", style: TextStyle(color: AppColors.hintColor))),
                ],
                rows: List.generate(
                  applications.length,
                      (index) => _applicationDataRow(applications[index]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  DataRow _applicationDataRow(InternshipApplicationModel application) {
    return DataRow(
      cells: [
        DataCell(Text(application.name, style: const TextStyle(color: AppColors.textColor))),
        DataCell(Text(application.internshipName, style: const TextStyle(color: AppColors.textColor))),
        DataCell(Text(DateFormat('dd MMM, yyyy').format(application.appliedAt.toDate()), style: const TextStyle(color: AppColors.textColor))),
        DataCell(Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
              color: _getStatusColor(application.status).withOpacity(0.2),
              borderRadius: BorderRadius.circular(5)
          ),
          child: Text(
            application.status.replaceAll('_', ' ').capitalizeFirst!,
            style: TextStyle(color: _getStatusColor(application.status)),
          ),
        ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch(status) {
      case 'payment_pending':
        return Colors.orangeAccent;
      case 'verified':
        return Colors.greenAccent;
      case 'rejected':
        return Colors.redAccent;
      default:
        return AppColors.grey;
    }
  }
}