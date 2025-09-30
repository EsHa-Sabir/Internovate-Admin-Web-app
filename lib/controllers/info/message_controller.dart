import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:internovate_admin_panel/utils/helpers/widgets/snackbar_widget.dart';

import '../../models/contact/contact_model.dart';

class MessagesController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  var messages = <ContactModel>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMessages();
  }

  Future<void> fetchMessages() async {
    try {
      isLoading.value = true;
      final snapshot = await _db.collection('contacts').orderBy('createdAt', descending: true).get();
      messages.value = snapshot.docs.map((doc) => ContactModel.fromJson(doc.data())).toList();
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch messages: $e', Colors.red);
    } finally {
      isLoading.value = false;
    }
  }
}