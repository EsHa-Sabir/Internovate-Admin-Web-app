import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/colors/app_colors.dart';
import '../../controllers/banner/banner_controller.dart';
import '../../models/banner/banner_model.dart';
import '../../utils/responsive/responsive.dart';

class AddEditBannerScreen extends StatefulWidget {
  final BannerModel? banner;
  const AddEditBannerScreen({Key? key, this.banner}) : super(key: key);

  @override
  _AddEditBannerScreenState createState() => _AddEditBannerScreenState();
}

class _AddEditBannerScreenState extends State<AddEditBannerScreen> {
  final BannerController controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  bool get isEditMode => widget.banner != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.banner?.title ?? '');
    _descController = TextEditingController(text: widget.banner?.description ?? '');
    controller.selectedImage.value = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? "Edit Banner" : "Add New Banner"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: _saveBanner,
              child: const Text("SAVE", style: TextStyle(fontWeight: FontWeight.bold,color: Colors.green)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Responsive(
          desktop: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildImagePreview()),
              const SizedBox(width: 24),
              Expanded(flex: 3, child: _buildForm()),
            ],
          ),
          mobile: Column(
            children: [
              _buildImagePreview(),
              const SizedBox(height: 24),
              _buildForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Banner Preview", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Obx(() {
              if (controller.selectedImage.value != null) {
                return Image.memory(controller.selectedImage.value!, height: 180, fit: BoxFit.contain);
              }
              if (isEditMode) {
                return CachedNetworkImage(imageUrl: widget.banner!.bannerImage, height: 180, fit: BoxFit.contain);
              }
              return InkWell(
                onTap: () => controller.pickImage(),
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(color: AppColors.cardColor.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Icon(Icons.add_a_photo_outlined, size: 60)),
                ),
              );
            }),
            const SizedBox(height: 16),
            FilledButton.icon(
              // --- BUTTON COLOR FIX ---
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              icon: const Icon(Icons.upload_file, size: 18,color: Colors.white,),
              label: Text(isEditMode ? "Change Image" : "Pick Image",style: TextStyle(color: Colors.white),),
              onPressed: () => controller.pickImage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Banner Details", style: Theme.of(context).textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Banner Title"),
                validator: (v) => v!.isEmpty ? "Title is required" : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Banner Description"),
                maxLines: 4,
                validator: (v) => v!.isEmpty ? "Description is required" : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveBanner() {
    if (_formKey.currentState!.validate()) {
      if (isEditMode) {
        controller.updateBanner(
          widget.banner!,
          _titleController.text,
          _descController.text,
        );
      } else {
        controller.addBanner(
          _titleController.text,
          _descController.text,
        );
      }
    }
  }
}