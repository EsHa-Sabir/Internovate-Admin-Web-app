import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';
import 'package:internovate_admin_panel/controllers/hackathon/hackathon_controller.dart';
import 'package:internovate_admin_panel/models/hackathons/hackathon_model.dart';
import 'package:internovate_admin_panel/utils/helpers/widgets/snackbar_widget.dart';
import 'package:internovate_admin_panel/utils/responsive/responsive.dart';

class AddEditHackathonScreen extends StatefulWidget {
  final Hackathon? hackathon;
  const AddEditHackathonScreen({Key? key, this.hackathon}) : super(key: key);

  @override
  State<AddEditHackathonScreen> createState() => _AddEditHackathonScreenState();
}

class _AddEditHackathonScreenState extends State<AddEditHackathonScreen> {
  final HackathonController controller = Get.find();
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title, _desc, _link;
  DateTime? _startDate, _endDate;
  String? _selectedStatus;

  bool get isEditMode => widget.hackathon != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.hackathon?.title ?? '');
    _desc = TextEditingController(text: widget.hackathon?.description ?? '');
    _link = TextEditingController(text: widget.hackathon?.registrationLink ?? '');
    _startDate = widget.hackathon?.startDate.toDate();
    _endDate = widget.hackathon?.endDate.toDate();
    _selectedStatus = widget.hackathon?.status;
    controller.selectedImage.value = null;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Hackathon' : 'Add New Hackathon'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,

              ),

              onPressed: _saveHackathon,
              child: const Text("SAVE",style: TextStyle(color: AppColors.primary,fontWeight: FontWeight.bold,),),
            ),
          )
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
            Text("Hackathon Image", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Obx(() {
              if (controller.selectedImage.value != null) {
                return Image.memory(controller.selectedImage.value!, height: 180, fit: BoxFit.contain);
              }
              if (isEditMode && widget.hackathon!.imageUrl.isNotEmpty) {
                return CachedNetworkImage(imageUrl: widget.hackathon!.imageUrl, height: 180, fit: BoxFit.contain);
              }
              return InkWell(
                onTap: controller.pickImage,
                child: Container(
                  height: 180,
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
              Text("Hackathon Details", style: Theme.of(context).textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'Hackathon Title'), validator: (v) => v!.isEmpty ? 'Title is required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _desc, decoration: const InputDecoration(labelText: 'Description'), maxLines: 5, validator: (v) => v!.isEmpty ? 'Description is required' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _link, decoration: const InputDecoration(labelText: 'Registration Link'), validator: (v) => v!.isEmpty ? 'Link is required' : null),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                hint: const Text("Select Status"),
                items: ['Register', 'Live', 'Finished'].map((String status) {
                  return DropdownMenuItem<String>(value: status, child: Text(status));
                }).toList(),
                onChanged: (newValue) => setState(() => _selectedStatus = newValue),
                decoration: const InputDecoration(labelText: "Status", prefixIcon: Icon(Icons.flag_outlined)),
                validator: (v) => v == null ? "Status is required" : null,
              ),
              const SizedBox(height: 24),
              Responsive(
                desktop: Row(
                  children: [
                    Expanded(child: _buildDatePicker("Start Date", _startDate, (date) => setState(() => _startDate = date))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDatePicker("End Date", _endDate, (date) => setState(() => _endDate = date))),
                  ],
                ),
                mobile: Column(
                  children: [
                    _buildDatePicker("Start Date", _startDate, (date) => setState(() => _startDate = date)),
                    const SizedBox(height: 16),
                    _buildDatePicker("End Date", _endDate, (date) => setState(() => _endDate = date)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(String label, DateTime? date, Function(DateTime) onDateSelected) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(label),

        const SizedBox(height: 8),

        InkWell(

          onTap: () async {

            final selectedDate = await showDatePicker(

              context: context,

              initialDate: date ?? DateTime.now(),

              firstDate: DateTime(2022),

              lastDate: DateTime(2030),

              builder: (context, child) {

                return Theme(

                  data: ThemeData.dark().copyWith(

                    colorScheme: const ColorScheme.dark(

                      primary: AppColors.primary,

                      onPrimary: Colors.white,

                      surface: AppColors.cardColor,

                      onSurface: AppColors.textColor,

                    ),

                    dialogBackgroundColor: AppColors.backgroundColor,

                  ),

                  child: child!,

                );

              },

            );

            if (selectedDate != null) onDateSelected(selectedDate);

          },

          child: Container(

            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),

            decoration: BoxDecoration(

              border: Border.all(color: AppColors.hintColor.withOpacity(0.5)),

              borderRadius: BorderRadius.circular(8),

            ),

            child: Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                Text(date != null ? DateFormat.yMMMd().format(date) : "Select Date"),

                const Icon(Icons.calendar_today, size: 18),

              ],

            ),

          ),

        ),

      ],

    );

  }



  void _saveHackathon() {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null || _endDate == null) {
        showSnackBar("Error", "Please select both start and end dates.", Colors.red);
        return;
      }
      Map<String, dynamic> data = {
        'title': _title.text,
        'description': _desc.text,
        'registrationLink': _link.text,
        'startDate': Timestamp.fromDate(_startDate!),
        'endDate': Timestamp.fromDate(_endDate!),
        'status': _selectedStatus,
      };

      if (isEditMode) {
        controller.updateHackathon(widget.hackathon!.id, data, widget.hackathon!.publicId);
      } else {
        controller.addHackathon(data);
      }
    }
  }
}