import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../utils/responsive/responsive.dart';


class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find();
    final _formKey = GlobalKey<FormState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        actions: [
          Obx(() => Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                foregroundColor: Colors.green,
                backgroundColor: Colors.transparent

              ),
              onPressed: controller.isUpdating.value ? null : () {
                if(_formKey.currentState!.validate()) {
                  controller.updateAdminProfile(); // Ab arguments ki zaroorat nahi
                }
              },
              child: controller.isUpdating.value
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text("SAVE CHANGES"),
            ),
          )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value || controller.admin.value == null) {
          return const Center(child: CupertinoActivityIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Responsive(
            desktop: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildProfileCard(controller)),
                const SizedBox(width: 24),
                Expanded(flex: 3, child: _buildFormCard(controller, _formKey)),
              ],
            ),
            mobile: Column(
              children: [
                _buildProfileCard(controller),
                const SizedBox(height: 24),
                _buildFormCard(controller, _formKey),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProfileCard(AuthController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Obx(() => CircleAvatar(
              radius: 60,
              backgroundColor: AppColors.darkGrey,
              backgroundImage: controller.selectedImage.value != null
                  ? MemoryImage(controller.selectedImage.value!)
                  : (controller.admin.value?.imageUrl != null
                  ? CachedNetworkImageProvider(controller.admin.value!.imageUrl!)
                  : null) as ImageProvider?,
              child: controller.selectedImage.value == null && controller.admin.value?.imageUrl == null
                  ? const Icon(Icons.person, size: 60, color: AppColors.hintColor)
                  : null,
            )),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => controller.pickImage(),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Obx(() => Text(controller.selectedImage.value != null ? "Image Selected" : "Change Image")),
                ),
                Obx(() {
                  if (controller.admin.value?.imageUrl != null && controller.selectedImage.value == null) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: IconButton(
                        onPressed: () => controller.removeProfileImage(),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: "Remove Image",
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.redAccent.withOpacity(0.1),
                          foregroundColor: Colors.redAccent,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                })
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            Obx(() => Text(controller.admin.value!.username, style: Get.textTheme.headlineSmall)),
            const SizedBox(height: 4),
            Obx(() => Text(controller.admin.value!.email, style: Get.textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(AuthController controller, GlobalKey<FormState> formKey) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Basic Information", style: Get.textTheme.titleLarge),
              const Divider(height: 24),
              _buildTextField(controller: controller.nameC, label: "Username", icon: Icons.person_outline),
              const SizedBox(height: 20),
              _buildTextField(controller: controller.phoneC, label: "Phone", icon: Icons.phone_outlined),
              const SizedBox(height: 20),
              _buildTextField(controller: controller.experienceC, label: "Experience", icon: Icons.work_history_outlined, isRequired: false),
              const SizedBox(height: 20),
              _buildTextField(controller: controller.bioC, label: "About / Bio", icon: Icons.info_outline, maxLines: 4, isRequired: false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (value) {
        if (isRequired && (value == null || value.isEmpty)) {
          return 'This field cannot be empty';
        }
        return null;
      },
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: AppColors.hintColor)),
    );
  }
}