import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/course_model.dart';

class CourseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _coursesRef {
    return _db.collection('users').doc(uid).collection('courses');
  }

  CollectionReference<Map<String, dynamic>> get _assignmentsRef {
    return _db.collection('users').doc(uid).collection('assignments');
  }

  Stream<List<CourseModel>> coursesStream() {
    return _coursesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return CourseModel.fromFirestore(doc);
      }).toList();
    });
  }

  Stream<CourseModel?> courseStream(String courseId) {
    return _coursesRef.doc(courseId).snapshots().map((doc) {
      if (!doc.exists) return null;

      return CourseModel.fromFirestore(doc);
    });
  }

  Future<List<CourseModel>> getCoursesOnce() async {
    final snapshot = await _coursesRef.orderBy('createdAt').get();

    return snapshot.docs.map((doc) {
      return CourseModel.fromFirestore(doc);
    }).toList();
  }

  Future<String> addCourse(CourseModel course) async {
    final doc = await _coursesRef.add({
      ...course.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  Future<void> updateCourse(CourseModel course) async {
    if (course.id.isEmpty) {
      throw Exception('Course ID is required for update');
    }

    final batch = _db.batch();

    final courseDoc = _coursesRef.doc(course.id);

    batch.update(courseDoc, {
      ...course.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final linkedAssignments = await _assignmentsRef
        .where('courseId', isEqualTo: course.id)
        .get();

    for (final assignment in linkedAssignments.docs) {
      batch.update(assignment.reference, {
        'courseName': course.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Future<void> deleteCourse(String courseId) async {
    final batch = _db.batch();

    batch.delete(_coursesRef.doc(courseId));

    final linkedAssignments = await _assignmentsRef
        .where('courseId', isEqualTo: courseId)
        .get();

    for (final assignment in linkedAssignments.docs) {
      batch.delete(assignment.reference);
    }

    await batch.commit();
  }
}