import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationModel {
  final String id;
  final String taskId;
  final String volunteerId;
  final String volunteerName;
  final String volunteerEmail;
  final String status; // Standardized: 'pending', 'approved', 'rejected'
  final DateTime appliedAt;

  ApplicationModel({
    required this.id,
    required this.taskId,
    required this.volunteerId,
    required this.volunteerName,
    required this.volunteerEmail,
    required this.status,
    required this.appliedAt,
  });

  factory ApplicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    DateTime parsedDate = DateTime.now();
    if (data['appliedAt'] is Timestamp) {
      parsedDate = (data['appliedAt'] as Timestamp).toDate();
    }

    return ApplicationModel(
      id: doc.id,
      taskId: data['taskId'] ?? '',
      volunteerId: data['volunteerId'] ?? '',
      volunteerName: data['volunteerName'] ?? 'Anonymous Volunteer',
      volunteerEmail: data['volunteerEmail'] ?? '',
      status: data['status'] ?? 'pending',
      appliedAt: parsedDate,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'taskId': taskId,
      'volunteerId': volunteerId,
      'volunteerName': volunteerName,
      'volunteerEmail': volunteerEmail,
      'status': status,
      'appliedAt': Timestamp.fromDate(appliedAt),
    };
  }
}
