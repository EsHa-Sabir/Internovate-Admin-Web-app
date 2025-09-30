import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/colors/app_colors.dart';
import '../../controllers/banner/banner_controller.dart';
import '../../models/banner/banner_model.dart';
import '../../utils/helpers/widgets/confirmation_dialog.dart';
import '../../utils/responsive/responsive.dart';
import 'edit_banner_screen.dart';

class AllBannersScreen extends StatelessWidget {
  const AllBannersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final BannerController controller = Get.put(BannerController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ Header Section
            Container(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  if (!Responsive.isDesktop(context))
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                  if (!Responsive.isDesktop(context)) const SizedBox(width: 16),
                  Text(
                    "Manage Banners",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.isDesktop(context) ? 24 : 22,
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
                      "Add New",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () =>
                        Get.to(() => const AddEditBannerScreen()),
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

              if (controller.banners.isEmpty) {
                return const Center(
                  child: Text(
                    "No banners found.\nClick '+' to add a new banner.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: AppColors.hintColor),
                  ),
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = (constraints.maxWidth > 1200)
                      ? 4
                      : (constraints.maxWidth > 800)
                      ? 3
                      : (constraints.maxWidth > 500)
                      ? 2
                      : 1;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: controller.banners.length,
                    itemBuilder: (context, index) {
                      final banner = controller.banners[index];
                      return _BannerCard(
                        banner: banner,
                        controller: controller,
                      );
                    },
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.controller});
  final BannerModel banner;
  final BannerController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Banner Image
          Expanded(
            flex: 3,
            child: CachedNetworkImage(
              imageUrl: banner.bannerImage,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
              const Center(child: CupertinoActivityIndicator()),
              errorWidget: (context, url, error) =>
              const Center(child: Icon(Icons.error)),
            ),
          ),

          // ✅ Details + Actions
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        banner.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        banner.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.hintColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.blueAccent,
                          size: 20,
                        ),
                        tooltip: "Edit Banner",
                        onPressed: () {
                          Get.to(() => AddEditBannerScreen(banner: banner));
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_forever_outlined,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        tooltip: "Delete Banner",
                        onPressed: () {
                          showDeleteConfirmationDialog(
                            title: "Delete Banner?",
                            middleText:
                            "Are you sure you want to delete '${banner.title}'?",
                            onConfirm: () {
                              controller.deleteBanner(banner);
                              Get.back();
                            },
                          );
                        },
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
}
