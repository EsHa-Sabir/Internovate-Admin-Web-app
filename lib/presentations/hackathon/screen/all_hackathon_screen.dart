import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../config/colors/app_colors.dart';
import '../../../controllers/hackathon/hackathon_controller.dart';
import '../../../models/hackathons/hackathon_model.dart';
import '../../../utils/helpers/widgets/confirmation_dialog.dart';
import '../../../utils/responsive/responsive.dart';
import 'add_edit_hackathon_screen.dart';

class AllHackathonsScreen extends StatelessWidget {
  const AllHackathonsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final HackathonController controller = Get.put(HackathonController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ✅ Custom Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (!Responsive.isDesktop(context))
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        "Hackathons",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                if (Responsive.isDesktop(context))
                  const Text(
                    "Hackathons",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                  icon: const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "New Hackathon",
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () => Get.to(() => const AddEditHackathonScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ✅ Body
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CupertinoActivityIndicator());
            }
            if (controller.hackathons.isEmpty) {
              return const Center(child: Text("No hackathons found."));
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = 1;
                if (constraints.maxWidth > 1200) {
                  crossAxisCount = 3;
                } else if (constraints.maxWidth > 700) {
                  crossAxisCount = 2;
                }
                // Card ki height yahan se adjust karein (width / height)
                double childAspectRatio = (constraints.maxWidth < 500)
                    ? 0.9
                    : 0.95;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: childAspectRatio,
                  ),
                  itemCount: controller.hackathons.length,
                  itemBuilder: (context, index) {
                    final hackathon = controller.hackathons[index];
                    return _HackathonCard(
                      hackathon: hackathon,
                      controller: controller,
                    );
                  },
                );
              },
            );
          }),
        ],
      ),
    );
  }
}

// --- NAYA AUR PROFESSIONAL CARD DESIGN ---
class _HackathonCard extends StatelessWidget {
  const _HackathonCard({required this.hackathon, required this.controller});
  final Hackathon hackathon;
  final HackathonController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image with Status Banner Overlay
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: CachedNetworkImage(
                  imageUrl: hackathon.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CupertinoActivityIndicator()),
                  errorWidget: (context, url, error) => const Center(child: Icon(Icons.error)),
                ),
              ),
              // --- NAYA "STATUS BANNER" ---
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 100,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(hackathon.status),
                    borderRadius: const BorderRadius.only(

                      bottomLeft: Radius.circular(5),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      hackathon.status ?? 'N/A',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // 2. Details Section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title & Description
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hackathon.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        hackathon.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.hintColor),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),

                  // --- NAYA "CARD FOOTER" ---
                  // Date aur Action Buttons ek hi line mein
                  Column(
                    children: [
                      const Divider(height: 16, color: AppColors.darkGrey),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Date
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 14, color: AppColors.hintColor),
                              const SizedBox(width: 6),
                              Text(
                                '${DateFormat.yMMMd().format(hackathon.startDate.toDate())}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.hintColor),
                              ),
                            ],
                          ),
                          // Action Buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 20),
                                tooltip: "Edit Hackathon",
                                onPressed: () => Get.to(() => AddEditHackathonScreen(hackathon: hackathon)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 20),
                                tooltip: "Delete Hackathon",
                                onPressed: () => showDeleteConfirmationDialog(
                                  title: 'Delete Hackathon',
                                  middleText: 'Are you sure you want to delete "${hackathon.title}"?',
                                  onConfirm: () {
                                    controller.deleteHackathon(hackathon);
                                    Get.back();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'live': return Colors.green.shade700;
      case 'finished': return AppColors.darkGrey;
      case 'upcoming': case 'register': return AppColors.primary;
      default: return AppColors.grey;
    }
  }
}