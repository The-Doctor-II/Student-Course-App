import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CourseModel({
    this.id = '',
    required this.name,
    required this.code,
    required this.instructor,
    this.createdAt,
    this.updatedAt,
  });

  factory CourseModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    final createdAtValue = data['createdAt'];
    final updatedAtValue = data['updatedAt'];

    return CourseModel(
      id: doc.id,
      name: data['name'] ?? '',
      code: data['code'] ?? '',
      instructor: data['instructor'] ?? '',
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
      updatedAt: updatedAtValue is Timestamp ? updatedAtValue.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
      'instructor': instructor,
    };
  }

  CourseModel copyWith({
    String? id,
    String? name,
    String? code,
    String? instructor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CourseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      instructor: instructor ?? this.instructor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}