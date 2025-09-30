import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import '../../models/contact/our_info_model.dart';
import '../../models/contact/payment_info_model.dart';
import '../../utils/helpers/widgets/snackbar_widget.dart';



class InfoController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  var isLoading = true.obs;
  var isUpdating = false.obs; // For save button loading state
  var ourInfo = Rx<OurInfoModel?>(null);
  var paymentInfo = Rx<PaymentInfoModel?>(null);

  late TextEditingController emailC, phoneC, whatsappC;
  late TextEditingController jazzNameC, jazzNumC, easyNumC, bankNameC, accTitleC, accNumC, amountC;

  @override
  void onInit() {
    super.onInit();
    emailC = TextEditingController(); phoneC = TextEditingController(); whatsappC = TextEditingController();
    jazzNameC = TextEditingController(); jazzNumC = TextEditingController(); easyNumC = TextEditingController();
    bankNameC = TextEditingController(); accTitleC = TextEditingController(); accNumC = TextEditingController(); amountC = TextEditingController();
    fetchInfo();
  }

  @override
  void onClose() {
    emailC.dispose(); phoneC.dispose(); whatsappC.dispose();
    jazzNameC.dispose(); jazzNumC.dispose(); easyNumC.dispose();
    bankNameC.dispose(); accTitleC.dispose(); accNumC.dispose(); amountC.dispose();
    super.onClose();
  }

  Future<void> fetchInfo() async {
    try {
      isLoading.value = true;
      final ourInfoDoc = await _db.collection('ourInformation').doc('mainInfo').get();
      if (ourInfoDoc.exists) {
        ourInfo.value = OurInfoModel.fromJson(ourInfoDoc.data()!);
        emailC.text = ourInfo.value!.email;
        phoneC.text = ourInfo.value!.phone;
        whatsappC.text = ourInfo.value!.whatsapp;
      }

      final paymentDoc = await _db.collection('paymentInfo').doc('mainPayment').get();
      if (paymentDoc.exists) {
        paymentInfo.value = PaymentInfoModel.fromJson(paymentDoc.data()!);
        jazzNameC.text = paymentInfo.value!.jazzCashHolderName;
        jazzNumC.text = paymentInfo.value!.jazzCashNumber;
        easyNumC.text = paymentInfo.value!.easyPaisaNumber;
        bankNameC.text = paymentInfo.value!.bankName;
        accTitleC.text = paymentInfo.value!.accountTitle;
        accNumC.text = paymentInfo.value!.accountNumber;
        amountC.text = paymentInfo.value!.amount;
      }
    } catch (e) {
      showSnackBar('Error', 'Failed to fetch information: $e', Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateInfo() async {
    try {
      isUpdating.value = true;
      EasyLoading.show(status: 'Saving...');
      Map<String, dynamic> contactData = {'email': emailC.text, 'phone': phoneC.text, 'whatsapp': whatsappC.text};
      await _db.collection('ourInformation').doc('ourInfo').set(contactData, SetOptions(merge: true));

      Map<String, dynamic> paymentData = {
        'amount': amountC.text, 'jazzCashHolderName': jazzNameC.text,
        'jazzCashNumber': jazzNumC.text, 'easyPaisaNumber': easyNumC.text,
        'bankName': bankNameC.text, 'accountTitle': accTitleC.text,
        'accountNumber': accNumC.text,
      };
      await _db.collection('paymentInfo').doc('mainPayment').set(paymentData, SetOptions(merge: true));

      EasyLoading.dismiss();
      showSnackBar('Success', 'Information updated successfully!', Colors.green);
    } catch (e) {
      EasyLoading.dismiss();
      showSnackBar('Error', 'Failed to update information: $e', Colors.red);
    } finally {
      isUpdating.value = false;
    }
  }
}