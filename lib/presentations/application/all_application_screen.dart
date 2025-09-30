import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';
import 'package:internovate_admin_panel/controllers/application/application_controller.dart';
import 'package:internovate_admin_panel/models/internship/internship_application_model.dart';
import '../../utils/helpers/widgets/confirmation_dialog.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart';
import '../../utils/responsive/responsive.dart';
import '../internship/screen/user_task_progress_screen.dart';


class AllApplicationsScreen extends StatelessWidget {
  const AllApplicationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ApplicationsController controller = Get.put(ApplicationsController());

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- PROFESSIONAL HEADER ---
            Row(
              children: [
                if (!Responsive.isDesktop(context))
                  IconButton(
                    icon: const Icon(Icons.menu, color: AppColors.textColor),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                const SizedBox(width: 10),
                Text(
                  "All Applications",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // --- SEARCH & FILTER CARD ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (value) => controller.updateSearchQuery(value),
                      decoration: const InputDecoration(
                        hintText: "Search by applicant name or internship...",
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFilterChips(controller),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- APPLICATIONS TABLE ---
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CupertinoActivityIndicator());
              }
              if (controller.filteredApplications.isEmpty) {
                return const Center(child: Text("No applications match your filters."));
              }
              return SizedBox(
                width: double.infinity,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: PaginatedDataTable(
                    header: Text('Applications (${controller.filteredApplications.length})'),
                    rowsPerPage: PaginatedDataTable.defaultRowsPerPage,
                    showCheckboxColumn: false,
                    columns: const [
                      DataColumn(label: Text('Applicant')),
                      DataColumn(label: Text('Internship')),
                      DataColumn(label: Text('Applied On')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    source: _ApplicationDataSource(
                      applications: controller.filteredApplications,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(ApplicationsController controller) {
    final statuses = ['All', 'payment_pending', 'ongoing', 'rejected', 'completed', 'expired'];
    return Obx(() => Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: statuses.map((status) {
        final isSelected = controller.selectedStatus.value == status;
        return FilterChip(
          label: Text(status.replaceAll('_', ' ').capitalizeFirst!),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) controller.filterByStatus(status);
          },
          selectedColor: AppColors.primary,
          checkmarkColor: Colors.white,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : AppColors.hintColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        );
      }).toList(),
    ));
  }
}

class _ApplicationDataSource extends DataTableSource {
  final List<InternshipApplicationModel> applications;
  final ApplicationsController controller = Get.find();

  _ApplicationDataSource({required this.applications});

  @override
  DataRow getRow(int index) {
    final application = applications[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(application.name)),
        DataCell(Text(application.internshipName, overflow: TextOverflow.ellipsis)),
        DataCell(Text(DateFormat.yMMMd().format(application.appliedAt.toDate()))),
        DataCell(_buildStatusChip(application.status)),
        DataCell(Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (application.status == 'ongoing' || application.status == 'completed')
              IconButton(
                icon: const Icon(Icons.assessment_outlined, color: Colors.green),
                tooltip: "View Task Progress",
                onPressed: () => Get.to(() => UserTaskProgressScreen(application: application)),
              ),
            IconButton(
              icon: const Icon(Icons.visibility_outlined, color: AppColors.primary),
              tooltip: "View Details & Update",
              onPressed: () => _showDetailsDialog(application),
            ),
            IconButton(
              icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
              tooltip: "Delete",
              onPressed: () => showDeleteConfirmationDialog(
                title: "Delete Application?",
                middleText: "Are you sure to delete application by ${application.name}?",
                onConfirm: () {
                  controller.deleteApplication(application);
                  Get.back();
                },
              ),
            ),
          ],
        )),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => applications.length;
  @override
  int get selectedRowCount => 0;

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'verified': case 'ongoing': color = AppColors.primary; break;
      case 'rejected': color = Colors.redAccent; break;
      case 'completed': color = Colors.blueAccent; break;
      case 'expired': color = AppColors.darkGrey; break;
      default: color = Colors.orangeAccent;
    }
    return Chip(
      label: Text(status.replaceAll('_', ' ').capitalizeFirst!),
      backgroundColor: color.withOpacity(0.15),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      side: BorderSide.none,
    );
  }

  void _showDetailsDialog(InternshipApplicationModel app) {
    DateTime? startDate = app.internshipStartDate?.toDate();
    DateTime? endDate = app.internshipEndDate?.toDate();
    String currentStatus = app.status;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(app.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close))
          ],
        ),
        content: SizedBox(
          width: Get.width * 0.55, // Desktop par behtar lagega
          child: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: ListBody(
                  children: [
                    _buildSectionTitle("Update Status & Duration"),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Application Status:"),
                        DropdownButton<String>(
                          value: currentStatus,
                          dropdownColor: AppColors.darkGrey,
                          items: ['payment_pending', 'ongoing', 'rejected', 'completed', 'expired']
                              .map((s) => DropdownMenuItem(value: s, child: Text(s.replaceAll('_', ' ').capitalizeFirst!)))
                              .toList(),
                          onChanged: (newStatus) {
                            if (newStatus != null) {
                              setState(() => currentStatus = newStatus);
                            }
                          },
                        ),
                      ],
                    ),
                    if (currentStatus == 'ongoing' || currentStatus == 'verified') ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildDatePicker(context, "Start Date", startDate, (date) => setState(() => startDate = date))),
                          const SizedBox(width: 16),
                          Expanded(child: _buildDatePicker(context, "End Date", endDate, (date) => setState(() => endDate = date))),
                        ],
                      ),
                    ],

                    const SizedBox(height: 24),
                    _buildSectionTitle("Applicant Information"),
                    const Divider(height: 20),
                    _detailRow("Internship:", app.internshipName),
                    _detailRow("Father's Name:", app.fatherName),
                    _detailRow("Phone:", app.phoneNumber ?? 'N/A'),

                    if (app.paymentReceiptUrl != null && app.paymentReceiptUrl!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildSectionTitle("Attachments"),
                      const Divider(height: 20),
                      const Text("Payment Receipt:", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () async {
                          if (!await launchUrl(Uri.parse(app.paymentReceiptUrl!))) {
                            showSnackBar('Error', 'Could not open image link.', Colors.red);
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(imageUrl: app.paymentReceiptUrl!, height: 200, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (app.resumeUrl != null && app.resumeUrl!.isNotEmpty) ...[
                      const Text("Resume:", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () async {
                          if (!await launchUrl(Uri.parse(app.resumeUrl!))) {
                            showSnackBar('Error', 'Could not open resume link.', Colors.red);
                          }
                        },
                        icon: const Icon(Icons.link),
                        label: const Text("View Resume"),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            // Button ka color theme se lene ke liye
            style: TextButton.styleFrom(foregroundColor: AppColors.hintColor),
            child: const Text("Cancel"),
          ),
          FilledButton(
            // --- BUTTON COLOR FIX ---
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary,foregroundColor: Colors.white),
            onPressed: () {
              if ((currentStatus == 'ongoing' || currentStatus == 'verified') && (startDate == null || endDate == null)) {
                showSnackBar("Error", "Please select both start and end dates.", Colors.red);
                return;
              }
              controller.updateApplicationStatus(
                app.applicationId!,
                currentStatus,
                startDate: startDate,
                endDate: endDate,
              );
              Get.back();
            },
            child: const Text("Update & Close"),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, String label, DateTime? date, Function(DateTime) onDateSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: date ?? DateTime.now(),
              firstDate: DateTime(2022),
              lastDate: DateTime(2030),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.dark().copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: AppColors.primary,
                      onPrimary: Colors.white,
                      surface: AppColors.cardColor,
                      onSurface: AppColors.textColor,
                    ),
                    dialogBackgroundColor: AppColors.backgroundColor,
                  ),
                  child: child!,
                );
              },
            );
            if (selectedDate != null) onDateSelected(selectedDate);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.hintColor.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date != null ? DateFormat.yMMMd().format(date) : "Select Date"),
                const Icon(Icons.calendar_today, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textColor)),
          Expanded(child: Text(value, style: const TextStyle(color: AppColors.hintColor))),
        ],
      ),
    );
  }
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
    );
  }

}