import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';
import 'package:internovate_admin_panel/controllers/internship/category_controller.dart';
import 'package:internovate_admin_panel/models/internship/internship_category_model.dart';
import 'package:internovate_admin_panel/utils/responsive/responsive.dart';

class AddEditCategoryScreen extends StatefulWidget {
  final InternshipCategoryModel? category;
  const AddEditCategoryScreen({Key? key, this.category}) : super(key: key);

  @override
  State<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends State<AddEditCategoryScreen> {
  final CategoryController controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;

  bool get isEditMode => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.categoryName ?? '');
    controller.selectedImage.value = null;
  }

  @override
  void dispose(){
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Category' : 'Add New Category'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: InkWell(
              onTap: (){
                _saveCategory();
              },
              child: const Text("SAVE",style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold
              ),),
            )),

        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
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
            Text("Category Image", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Obx(() {
              if (controller.selectedImage.value != null) {
                return Image.memory(controller.selectedImage.value!, height: 150, fit: BoxFit.contain);
              }
              if (isEditMode) {
                return CachedNetworkImage(imageUrl: widget.category!.categoryImage, height: 150, fit: BoxFit.contain);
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
              Text("Category Details", style: Theme.of(context).textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Category Name'),
                validator: (v) => v!.isEmpty ? 'Category name is required' : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCategory() {
    if (_formKey.currentState!.validate()) {
      if (isEditMode) {
        controller.updateCategory(widget.category!, _nameController.text);
      } else {
        controller.addCategory(_nameController.text);
      }
    }
  }
}