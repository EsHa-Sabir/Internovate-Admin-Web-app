import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/dashboard/dashboard_controller.dart';
import '../../../utils/responsive/responsive.dart';

import '../widgets/application_chat_widget.dart';
import '../widgets/dashboard_card_widget.dart';
import '../widgets/header.dart';
import '../widgets/recent_application_table.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.put(DashboardController());

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Header(),
            const SizedBox(height: 16),
            Obx(() {
              if (controller.isLoading.value) {
                return Center(child:CupertinoActivityIndicator());
              }
              return Column(
                children: [
                  _buildStatsGrid(controller, context),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          children: [
                            ApplicationChart(
                              chartData: controller.chartData,
                              bottomTitles: controller.chartBottomTitles,
                            ),
                            const SizedBox(height: 16),
                            if (Responsive.isMobile(context))
                              RecentApplicationsTable(applications: controller.recentApplications),
                          ],
                        ),
                      ),
                      if (!Responsive.isMobile(context))
                        const SizedBox(width: 16),
                      if (!Responsive.isMobile(context))
                        Expanded(
                          flex: 2,
                          child: RecentApplicationsTable(applications: controller.recentApplications),
                        ),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(DashboardController controller, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 4;
    if (screenWidth < 1100) crossAxisCount = 2;
    if (screenWidth < 600) crossAxisCount = 1;

    double childAspectRatio = screenWidth < 600 ? 2.5 : (screenWidth < 1100 ? 2.2 : 1.8);

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: childAspectRatio,
      ),
      children: [
        StatCard(
          title: "Total Internships",
          value: controller.totalInternships.value.toString(),
          icon: Icons.work_outline_rounded,
          color: Colors.blueAccent,
        ),
        StatCard(
          title: "Pending Applications",
          value: controller.pendingApplications.value.toString(),
          icon: Icons.hourglass_top_rounded,
          color: Colors.orangeAccent,
        ),
        StatCard(
          title: "Total Hackathons",
          value: controller.totalHackathons.value.toString(),
          icon: Icons.emoji_events_outlined,
          color: Colors.purpleAccent,
        ),
        StatCard(
          title: "Total Users",
          value: controller.totalUsers.value.toString(),
          icon: Icons.people_outline_rounded,
          color: Colors.tealAccent,
        ),
      ],
    );
  }
}