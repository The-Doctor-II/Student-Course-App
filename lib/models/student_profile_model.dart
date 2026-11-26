import 'package:cloud_firestore/cloud_firestore.dart';

class StudentProfileModel {
  final String uid;
  final String name;
  final String email;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  StudentProfileModel({
    required this.uid,
    required this.name,
    required this.email,
    this.createdAt,
    this.updatedAt,
  });

  factory StudentProfileModel.fromMap({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final createdAtValue = data['createdAt'];
    final updatedAtValue = data['updatedAt'];

    return StudentProfileModel(
      uid: uid,
      name: data['name'] ?? 'Student',
      email: data['email'] ?? '',
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
      updatedAt: updatedAtValue is Timestamp ? updatedAtValue.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
    };
  }
}