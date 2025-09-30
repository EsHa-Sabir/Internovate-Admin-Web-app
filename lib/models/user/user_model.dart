import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // ValueGetter ke liye

class UserModel {
  final String userId;
  final String username;
  final String email;
  final String? imageUrl;
  final String phone;
  final String? about;
  final String? instituteName;
  final String? experience;
  final bool isAdmin;
  final String? imagePublicId;
  String? token;
  final Timestamp createdAt;

  UserModel({
    required this.userId, required this.username, required this.email,
    this.imageUrl, this.instituteName, this.experience,
    required this.phone, this.about, required this.isAdmin,
    this.imagePublicId, this.token, required this.createdAt,
  });

  // --- FINAL COPYWITH METHOD (Handles null values correctly) ---
  UserModel copyWith({
    String? username,
    String? phone,
    String? about,
    String? experience,
    // ValueGetter ka istemal null values ko handle karne ke liye
    ValueGetter<String?>? imageUrl,
    ValueGetter<String?>? imagePublicId,
  }) {
    return UserModel(
      userId: userId,
      username: username ?? this.username,
      email: email,
      phone: phone ?? this.phone,
      about: about ?? this.about,
      experience: experience ?? this.experience,
      // Agar imageUrl function provide kiya gaya hai, toh uski value use karein, warna purani
      imageUrl: imageUrl != null ? imageUrl() : this.imageUrl,
      imagePublicId: imagePublicId != null ? imagePublicId() : this.imagePublicId,
      isAdmin: isAdmin,
      instituteName: instituteName,
      token: token,
      createdAt: createdAt,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? '', username: json['username'] ?? '',
      email: json['email'] ?? '', imageUrl: json['imageUrl'],
      instituteName: json['instituteName'], experience: json['experience'],
      phone: json['phone'] ?? '', about: json['about'],
      isAdmin: json['isAdmin'] ?? false, imagePublicId: json['imagePublicId'],
      token: json['token'], createdAt: json["createdAt"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId, 'username': username, 'email': email,
      'imageUrl': imageUrl, 'phone': phone, 'about': about,
      'instituteName': instituteName, 'experience': experience,
      'isAdmin': isAdmin, 'imagePublicId': imagePublicId,
      'token': token, 'createdAt': createdAt,
    };
  }
}