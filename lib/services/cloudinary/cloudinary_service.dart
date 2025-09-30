import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:internovate_admin_panel/api_key.dart';

class CloudinaryService {
  // --- ⚠️ IMPORTANT: Apni Cloudinary details yahan daalein ---
  final String _cloudinaryCloudName = cloudinaryCloudName;
  final String _cloudinaryUploadPreset = cloudinaryUploadPreset;
  final String _cloudinaryApiKey = cloudinaryApiKey;
  final String _cloudinaryApiSecret = cloudinaryApiSecret;
  // -------------------------------------------------------------------

  Future<Map<String, String>?> uploadImage(Uint8List imageData, {String? folder}) async {
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload");
    try {
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = _cloudinaryUploadPreset;

      if (folder != null) {
        request.fields['folder'] = folder;
      }

      request.files.add(http.MultipartFile.fromBytes('file', imageData, filename: 'upload.jpg'));

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final decodedData = json.decode(responseData);
        return {'url': decodedData['secure_url'], 'public_id': decodedData['public_id']};
      }
      return null;
    } catch (e) {
      Get.snackbar('Cloudinary Error', 'Failed to upload image: $e');
      return null;
    }
  }

  Future<bool> deleteImage(String publicId) async {
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/destroy");
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final stringToSign = "public_id=$publicId&timestamp=$timestamp$_cloudinaryApiSecret";
      final signature = sha1.convert(utf8.encode(stringToSign)).toString();

      final response = await http.post(
        url,
        body: {'public_id': publicId, 'api_key': _cloudinaryApiKey, 'timestamp': timestamp.toString(), 'signature': signature},
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}