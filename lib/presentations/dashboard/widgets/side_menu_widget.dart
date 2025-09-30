import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:internovate_admin_panel/services/auth/auth_service.dart';
import '../../../config/colors/app_colors.dart';
import '../../../controllers/auth/auth_controller.dart';

class SideMenu extends StatelessWidget {
  const SideMenu({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());
    final String currentRoute = Get.currentRoute;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.28, // ✅ Wider Drawer
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      elevation: 10,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardColor,
        ),
        child: Column(
          children: [
            // ✅ Clean Header (No Gradient)
            Obx(() {
              final admin = authController.admin.value;
              if (admin == null) {
                return const SizedBox(
                  height: 220,
                  child: Center(child: CupertinoActivityIndicator()),
                );
              }
              return Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary, // ✅ Solid Color
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Profile with edit button
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.white,
                          backgroundImage: admin.imageUrl != null
                              ? CachedNetworkImageProvider(admin.imageUrl!)
                              : null,
                          child: admin.imageUrl == null
                              ? const Icon(Icons.person,
                              color: AppColors.primary, size: 50)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () {
                              Get.back();
                              Get.toNamed('/edit-profile');
                            },
                            child: const CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.edit,
                                  color: AppColors.primary, size: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      admin.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      admin.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // ✅ Role Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        "Administrator",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 8),

            // ✅ Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8,),
                children: [
                  _menuItem("Dashboard", Icons.dashboard_rounded, '/dashboard',
                      currentRoute, onTap: () => Get.toNamed('/dashboard')),
                  _menuItem("Banners", Icons.image_outlined, '/banners',
                      currentRoute, onTap: () => Get.toNamed('/banners')),
                  _menuItem("Applications",
                      Icons.assignment_turned_in_outlined, '/applications',
                      currentRoute,
                      onTap: () => Get.toNamed('/applications')),
                  // SideMenu.dart mein iska naam "Internships" hi rakhein
                  _menuItem("Internships", Icons.work_outline_rounded, '/categories', currentRoute,
                      onTap: () => Get.toNamed('/categories')),
                  _menuItem("Hackathons", Icons.emoji_events_outlined,
                      '/hackathons', currentRoute,
                      onTap: () => Get.toNamed('/hackathons')),
                  // SideMenu ke _menuItem list mein yeh do items add karein
                  _menuItem("User Messages", Icons.message_outlined, '/messages', currentRoute, onTap: () {
                    Get.toNamed('/messages');
                  }),
                  _menuItem("Settings", Icons.settings_outlined, '/settings', currentRoute, onTap: () {
                    Get.toNamed('/settings');
                  }),
                ],
              ),
            ),

            // ✅ Logout at Bottom
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: _menuItem("Logout", Icons.logout_rounded, '', currentRoute,
                  isLogout: true, onTap: () => AuthService().signOut()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(
      String title,
      IconData icon,
      String route,
      String currentRoute, {
        required VoidCallback onTap,
        bool isLogout = false,
      }) {
    final bool isSelected = (currentRoute == route);

    return Material(
      color: isSelected
          ? AppColors.primary.withOpacity(0.12)
          : Colors.transparent,

      child: InkWell(

        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, ),
          child: Row(
            children: [
              Container(
                width: 5,
                height: 22,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),

                ),
              ),
              const SizedBox(width: 12),
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? AppColors.primary
                    : (isLogout ? Colors.redAccent : AppColors.hintColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : (isLogout ? Colors.redAccent : AppColors.textColor),
                    fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
