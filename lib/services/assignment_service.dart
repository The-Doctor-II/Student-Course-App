import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/assignment_model.dart';

enum AssignmentFilter {
  all,
  pending,
  completed,
  overdue,
}

class AssignmentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _assignmentsRef {
    return _db.collection('users').doc(uid).collection('assignments');
  }

  Stream<List<AssignmentModel>> assignmentsStream({
    String? courseId,
  }) {
    return _assignmentsRef.orderBy('deadline').snapshots().map((snapshot) {
      var assignments = snapshot.docs.map((doc) {
        return AssignmentModel.fromFirestore(doc);
      }).toList();

      if (courseId != null) {
        assignments = assignments.where((assignment) {
          return assignment.courseId == courseId;
        }).toList();
      }

      return assignments;
    });
  }

  Stream<List<AssignmentModel>> upcomingAssignmentsStream({
    int limit = 5,
  }) {
    return assignmentsStream().map((assignments) {
      final now = DateTime.now();

      final upcoming = assignments.where((assignment) {
        return !assignment.isCompleted &&
            assignment.deadline.isAfter(now);
      }).take(limit).toList();

      return upcoming;
    });
  }

  List<AssignmentModel> filterAssignments({
    required List<AssignmentModel> assignments,
    required AssignmentFilter filter,
  }) {
    final now = DateTime.now();

    switch (filter) {
      case AssignmentFilter.all:
        return assignments;

      case AssignmentFilter.pending:
        return assignments.where((assignment) {
          return !assignment.isCompleted &&
              assignment.deadline.isAfter(now);
        }).toList();

      case AssignmentFilter.completed:
        return assignments.where((assignment) {
          return assignment.isCompleted;
        }).toList();

      case AssignmentFilter.overdue:
        return assignments.where((assignment) {
          return !assignment.isCompleted &&
              assignment.deadline.isBefore(now);
        }).toList();
    }
  }

  Future<String> addAssignment(AssignmentModel assignment) async {
    final doc = await _assignmentsRef.add({
      ...assignment.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  Future<void> updateAssignment(AssignmentModel assignment) async {
    if (assignment.id.isEmpty) {
      throw Exception('Assignment ID is required for update');
    }

    await _assignmentsRef.doc(assignment.id).update({
      ...assignment.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleCompleted({
    required String assignmentId,
    required bool currentValue,
  }) async {
    await _assignmentsRef.doc(assignmentId).update({
      'isCompleted': !currentValue,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteAssignment(String assignmentId) async {
    await _assignmentsRef.doc(assignmentId).delete();
  }

  String getFilterLabel(AssignmentFilter filter) {
    switch (filter) {
      case AssignmentFilter.all:
        return 'All';
      case AssignmentFilter.pending:
        return 'Pending';
      case AssignmentFilter.completed:
        return 'Completed';
      case AssignmentFilter.overdue:
        return 'Overdue';
    }
  }

  String getStatusText(AssignmentModel assignment) {
    if (assignment.isCompleted) return 'Completed';

    if (assignment.deadline.isBefore(DateTime.now())) {
      return 'Overdue';
    }

    return 'Pending';
  }
}