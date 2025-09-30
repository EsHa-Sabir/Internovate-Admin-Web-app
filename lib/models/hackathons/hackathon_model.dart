import 'package:cloud_firestore/cloud_firestore.dart';

class Hackathon {
  final String id;
  final String title;
  final String description;
  final String publicId;
  final String imageUrl;
  final Timestamp startDate;
  final Timestamp endDate;
  final String registrationLink;
  final String? status;

  Hackathon({
    required this.id,
    required this.title,
    required this.description,
    required this.publicId,
    required this.imageUrl,
    required this.startDate,
    required this.endDate,
    required this.registrationLink,
    this.status,
  });

  factory Hackathon.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    String? statusFromDB = data['status'];
    String finalStatus;

    if (statusFromDB != null && statusFromDB.isNotEmpty) {
      finalStatus = statusFromDB;
    } else {
      final now = DateTime.now();
      final startDate = (data['startDate'] as Timestamp).toDate();
      final endDate = (data['endDate'] as Timestamp).toDate();

      if (now.isAfter(endDate)) {
        finalStatus = 'Finished';
      } else if (now.isBefore(startDate)) {
        // --- YAHAN CHANGE HAI ---
        finalStatus = 'Register'; // "Register" ki jagah "Upcoming"
      } else {
        finalStatus = 'Live';
      }
    }

    return Hackathon(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      publicId: data['publicId'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      startDate: data['startDate'] ?? Timestamp.now(),
      endDate: data['endDate'] ?? Timestamp.now(),
      registrationLink: data['registrationLink'] ?? '',
      status: finalStatus,
    );
  }
}