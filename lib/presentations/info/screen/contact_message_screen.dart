import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:internovate_admin_panel/config/colors/app_colors.dart';

import '../../../controllers/info/message_controller.dart';
import '../../../models/contact/contact_model.dart';
import '../../../utils/responsive/responsive.dart';


class ContactMessagesScreen extends StatelessWidget {
  const ContactMessagesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MessagesController controller = Get.put(MessagesController());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Aapka Header (waisa hi hai) ---
          Row(
            children: [
              if (!Responsive.isDesktop(context))
                IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.textColor),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              const SizedBox(width: 10),
              Text(
                "User Messages",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // --- Body ---
          Obx(() {
            if (controller.isLoading.value) {
              // Center mein show karne ke liye
              return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: const Center(child: CupertinoActivityIndicator())
              );
            }
            if (controller.messages.isEmpty) {
              // Center mein show karne ke liye
              return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: const Center(
                    child: Text(
                      "No contact messages found.",
                      style: TextStyle(fontSize: 16, color: AppColors.hintColor),
                    ),
                  )
              );
            }
            return ListView.builder(
              // --- LAYOUT FIX ---
              // Yeh 2 lines zaroori hain taake ListView, Column ke andar theek se kaam kare
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.messages.length,
              itemBuilder: (context, index) {
                final message = controller.messages[index];
                return _MessageCard(message: message);
              },
            );
          }),
        ],
      ),
    );
  }
}

// --- NAYA AUR PROFESSIONAL MESSAGE CARD ---
class _MessageCard extends StatelessWidget {
  final ContactModel message;
  const _MessageCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        // Styling to match app theme
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.hintColor,
        textColor: AppColors.textColor,
        collapsedTextColor: AppColors.textColor,
        shape: const Border(), // Default border hatane ke liye

        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.2),
          foregroundColor: AppColors.primary,
          child: Text(
            message.name.isNotEmpty ? message.name.substring(0, 1).toUpperCase() : 'U',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          message.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          message.email,
          style: const TextStyle(color: AppColors.hintColor, fontSize: 12),
        ),
        trailing: Text(
          DateFormat.yMMMd().format(message.createdAt.toDate()),
          style: const TextStyle(color: AppColors.hintColor, fontSize: 12),
        ),
        children: [
          const Divider(color: AppColors.darkGrey, height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Message:",
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                const SizedBox(height: 8),
                SelectableText( // Message ko copy karne ke liye
                  message.message,
                  style: const TextStyle(color: AppColors.textColor, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}