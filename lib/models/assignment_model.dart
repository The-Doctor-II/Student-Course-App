import 'package:cloud_firestore/cloud_firestore.dart';

class AssignmentModel {
  final String id;
  final String title;
  final String description;
  final String courseId;
  final String courseName;
  final DateTime deadline;
  final bool isCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AssignmentModel({
    this.id = '',
    required this.title,
    required this.description,
    required this.courseId,
    required this.courseName,
    required this.deadline,
    this.isCompleted = false,
    this.createdAt,
    this.updatedAt,
  });

  factory AssignmentModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc,
      ) {
    final data = doc.data() ?? {};

    final deadlineValue = data['deadline'];
    final createdAtValue = data['createdAt'];
    final updatedAtValue = data['updatedAt'];

    return AssignmentModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      courseId: data['courseId'] ?? '',
      courseName: data['courseName'] ?? '',
      deadline: deadlineValue is Timestamp
          ? deadlineValue.toDate()
          : DateTime.now(),
      isCompleted: data['isCompleted'] ?? false,
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
      updatedAt: updatedAtValue is Timestamp ? updatedAtValue.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'courseId': courseId,
      'courseName': courseName,
      'deadline': Timestamp.fromDate(deadline),
      'isCompleted': isCompleted,
    };
  }

  bool get isOverdue {
    return !isCompleted && DateTime.now().isAfter(deadline);
  }

  bool get isPending {
    return !isCompleted && deadline.isAfter(DateTime.now());
  }

  AssignmentModel copyWith({
    String? id,
    String? title,
    String? description,
    String? courseId,
    String? courseName,
    DateTime? deadline,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AssignmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}