import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/controllers/internship/internship_controller.dart';
import 'package:internovate_admin_panel/models/internship/internship_category_model.dart';
import 'package:internovate_admin_panel/models/internship/internship_model.dart';
import 'package:internovate_admin_panel/utils/responsive/responsive.dart';

import '../../../config/colors/app_colors.dart';

class AddEditInternshipScreen extends StatefulWidget {
  final InternshipCategoryModel category;
  final InternshipModel? internship;
  const AddEditInternshipScreen({Key? key, required this.category, this.internship}) : super(key: key);

  @override
  State<AddEditInternshipScreen> createState() => _AddEditInternshipScreenState();
}

class _AddEditInternshipScreenState extends State<AddEditInternshipScreen> {
  late final InternshipController controller;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _desc, _duration, _location;

  bool get isEditMode => widget.internship != null;

  @override
  void initState() {
    super.initState();
    controller = Get.find(tag: widget.category.categoryId);

    _name = TextEditingController(text: widget.internship?.internshipName ?? '');
    _desc = TextEditingController(text: widget.internship?.internshipDescription ?? '');
    _duration = TextEditingController(text: widget.internship?.duration ?? '2 Months');
    _location = TextEditingController(text: widget.internship?.location ?? 'Remote');
    controller.selectedImage.value = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Internship' : 'Add Internship'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent, // transparent background
                shadowColor: Colors.transparent,     // shadow bhi hata do
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onPressed: _saveInternship,
              child: const Text(
                "SAVE",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Responsive(
          desktop: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildImagePicker()),
              const SizedBox(width: 24),
              Expanded(flex: 3, child: _buildForm()),
            ],
          ),
          mobile: Column(
            children: [
              _buildImagePicker(),
              const SizedBox(height: 24),
              _buildForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Internship Image", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Obx(() {
              if (controller.selectedImage.value != null) {
                return Image.memory(controller.selectedImage.value!, height: 150, fit: BoxFit.contain);
              }
              if (isEditMode) {
                return CachedNetworkImage(imageUrl: widget.internship!.internshipImage!, height: 150, fit: BoxFit.contain);
              }
              return InkWell(
                onTap: controller.pickImage,
                child: Container(
                  height: 150, width: 150,
                  decoration: BoxDecoration(color: AppColors.cardColor, borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Icon(Icons.add_a_photo, size: 50)),
                ),
              );
            }),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.pickImage,
              icon: const Icon(Icons.upload_file),
              label: Text(isEditMode ? "Change Image" : "Pick Image"),
            )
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
              Text("Internship Details", style: Theme.of(context).textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Internship Name')),
              const SizedBox(height: 16),
              TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Description'), maxLines: 6),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: TextFormField(controller: _duration, decoration: const InputDecoration(labelText: 'Duration'))),
                  const SizedBox(width: 16),
                  Expanded(child: TextFormField(controller: _location, decoration: const InputDecoration(labelText: 'Location'))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveInternship() {
    if (_formKey.currentState!.validate()) {
      Map<String, dynamic> data = {
        'internshipName': _name.text,
        'internshipDescription': _desc.text,
        'duration': _duration.text,
        'location': _location.text,
        'categoryId': widget.category.categoryId,
        'categoryName': widget.category.categoryName,
      };

      if (isEditMode) {
        controller.updateInternship(widget.internship!.internshipId, data, widget.internship!.internshipImagePublicId);
      } else {
        controller.addInternship(data);
      }
    }
  }
}