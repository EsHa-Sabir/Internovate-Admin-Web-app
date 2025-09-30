import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';

import '../../../controllers/info/info_controller.dart';
import '../../../utils/responsive/responsive.dart';


class InfoManagementScreen extends StatelessWidget {
  const InfoManagementScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final InfoController controller = Get.put(InfoController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Custom Header (Bilkul aapke diye gaye design jaisa) ---
          Row(
            children: [
              if (!Responsive.isDesktop(context))
                IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.textColor),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              const SizedBox(width: 10),
              Text(
                "Settings",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Obx(() => FilledButton.icon(
                // Button ki styling ke liye 'style' property add karein
                style: FilledButton.styleFrom(
    backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white
    ),

                // Jab controller update kar raha ho, toh button disable ho jayega
                onPressed: controller.isUpdating.value ? null : () => controller.updateInfo(),

                icon: controller.isUpdating.value
                // Loading indicator
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child:CupertinoActivityIndicator()
                )
                // Normal icon
                    : const Icon(Icons.save, size: 18),

                label: const Text("Save Changes"),
              )),
            ],
          ),
          const SizedBox(height: 24),

          // --- Body ---
          Obx(() {
            if (controller.isLoading.value) {
              return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: const Center(child: CupertinoActivityIndicator())
              );
            }
            return Responsive(
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: _buildContactForm(controller)),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: _buildPaymentForm(controller)),
                ],
              ),
              mobile: Column(
                children: [
                  _buildContactForm(controller),
                  const SizedBox(height: 16),
                  _buildPaymentForm(controller),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildContactForm(InfoController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Our Contact Info", style: Get.textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(controller: controller.emailC, decoration: const InputDecoration(labelText: "Support Email", prefixIcon: Icon(Icons.email_outlined))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.phoneC, decoration: const InputDecoration(labelText: "Phone Number", prefixIcon: Icon(Icons.phone_outlined))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.whatsappC, decoration: const InputDecoration(labelText: "WhatsApp Number", prefixIcon: Icon(Icons.chat_bubble_outline))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentForm(InfoController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Payment Details", style: Get.textTheme.titleLarge),
              const Divider(height: 32),
              TextFormField(controller: controller.amountC, decoration: const InputDecoration(labelText: "Internship Amount", prefixIcon: Icon(Icons.attach_money))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.jazzNameC, decoration: const InputDecoration(labelText: "JazzCash Holder Name", prefixIcon: Icon(Icons.person_outline))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.jazzNumC, decoration: const InputDecoration(labelText: "JazzCash Number", prefixIcon: Icon(Icons.phone_android))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.easyNumC, decoration: const InputDecoration(labelText: "EasyPaisa Number", prefixIcon: Icon(Icons.phone_android))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.bankNameC, decoration: const InputDecoration(labelText: "Bank Name", prefixIcon: Icon(Icons.account_balance))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.accTitleC, decoration: const InputDecoration(labelText: "Bank Account Title", prefixIcon: Icon(Icons.person_pin_outlined))),
              const SizedBox(height: 16),
              TextFormField(controller: controller.accNumC, decoration: const InputDecoration(labelText: "Bank Account Number (IBAN)", prefixIcon: Icon(Icons.pin_outlined))),
            ],
          ),
        ),
      ),
    );
  }
}