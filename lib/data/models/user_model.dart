import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role; // Standardized: 'Volunteer' or 'Organization'
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  /// Factory method to convert a Firestore document snapshot securely into our model
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    // Safely parse Firestore Timestamp fields
    DateTime parsedDate = DateTime.now();
    if (data['createdAt'] is Timestamp) {
      parsedDate = (data['createdAt'] as Timestamp).toDate();
    }

    return UserModel(
      uid: doc.id,
      name: data['name'] ?? 'Unknown User',
      email: data['email'] ?? '',
      role: data['role'] ?? 'Volunteer',
      createdAt: parsedDate,
    );
  }

  /// Converts our data model object directly into a Firestore compatible Map payload
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
