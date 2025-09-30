import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';
import 'package:internovate_admin_panel/controllers/internship/task_controller.dart';
import 'package:internovate_admin_panel/models/internship/internship_task_model.dart';
import 'package:internovate_admin_panel/utils/responsive/responsive.dart';

class AddEditTaskScreen extends StatefulWidget {
  final String internshipId;
  final InternshipTaskModel? task;
  const AddEditTaskScreen({Key? key, required this.internshipId, this.task}) : super(key: key);

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  late final TaskController controller;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController, _descController;

  bool get isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    controller = Get.find(tag: widget.internshipId);
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descController = TextEditingController(text: widget.task?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Task' : 'Add New Task'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent, // transparent background
                shadowColor: Colors.transparent,     // shadow bhi hata do
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onPressed: _saveTask,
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
        padding: const EdgeInsets.all(24),
        child: Responsive(
          desktop: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Desktop par left side par thori information
              Expanded(
                flex: 2,
                child: _buildInfoCard(),
              ),
              const SizedBox(width: 24),
              // Desktop par right side par form
              Expanded(
                flex: 3,
                child: _buildForm(),
              ),
            ],
          ),
          mobile: _buildForm(), // Mobile par sirf form dikhayein
        ),
      ),
    );
  }

  // Information wala card
  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Task Information",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 32),
            Text(
              "Please provide a clear and concise title for the task.",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              "The description should include all necessary details, requirements, and submission guidelines for the internee.",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.hintColor),
            ),
          ],
        ),
      ),
    );
  }

  // Form wala card
  Widget _buildForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Task Details", style: Theme.of(context).textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => v!.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Task Description',
                  alignLabelWithHint: true, // Label ko top par align karega
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 70), // Icon ko top par align karega
                    child: Icon(Icons.description_outlined),
                  ),
                ),
                maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Description is required' : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      if (isEditMode) {
        controller.updateTask(widget.task!.taskId, _titleController.text, _descController.text);
      } else {
        controller.addTask(_titleController.text, _descController.text);
      }
    }
  }
}