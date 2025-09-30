import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/colors/app_colors.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../utils/responsive/responsive.dart';


class Header extends StatelessWidget {
  const Header({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // EditProfileScreen ke andar
    final AuthController authController = Get.find<AuthController>();

    return Row(
      children: [
        if (!Responsive.isDesktop(context))
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: AppColors.textColor),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
              const SizedBox(width: 16),
              Text(
                "Dashboard",
                style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        if (Responsive.isDesktop(context))
          const Text(
            "Dashboard",
            style: TextStyle(
                color: AppColors.textColor,
                fontSize: 24,
                fontWeight: FontWeight.bold),
          ),
        const Spacer(),
        // Search Bar (Optional)
        Expanded(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search...",
                hintStyle: const TextStyle(color: AppColors.hintColor),
                fillColor: AppColors.cardColor,
                filled: true,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: const Icon(Icons.search, color: AppColors.hintColor),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Profile Info
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Obx(() {
            final admin = authController.admin.value;
            if (admin == null) return SizedBox();
            return Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.green,
                  backgroundImage: admin.imageUrl !=null?CachedNetworkImageProvider(
                    admin.imageUrl!,
                  ):null,
                  child: admin.imageUrl == null
                      ? const Icon(
                    Icons.person,
                    color: AppColors.textColor,
                  )
                      : null,
                ),
                if (Responsive.isDesktop(context))
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Text(
                      admin.username,
                      style: const TextStyle(color: AppColors.textColor),
                    ),
                  ),
              ],
            );
          }),
        )
      ],
    );
  }
}