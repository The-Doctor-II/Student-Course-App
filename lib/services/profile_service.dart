import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/student_profile_model.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found');
    }

    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> get _profileRef {
    return _db
        .collection('users')
        .doc(uid)
        .collection('profile')
        .doc('info');
  }

  Stream<StudentProfileModel?> profileStream() {
    return _profileRef.snapshots().map((doc) {
      if (!doc.exists) return null;

      return StudentProfileModel.fromMap(
        uid: uid,
        data: doc.data() ?? {},
      );
    });
  }

  Future<StudentProfileModel?> getProfileOnce() async {
    final doc = await _profileRef.get();

    if (!doc.exists) return null;

    return StudentProfileModel.fromMap(
      uid: uid,
      data: doc.data() ?? {},
    );
  }

  Future<void> updateProfile({
    required String name,
  }) async {
    await _profileRef.update({
      'name': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _auth.currentUser?.updateDisplayName(name.trim());
  }
}