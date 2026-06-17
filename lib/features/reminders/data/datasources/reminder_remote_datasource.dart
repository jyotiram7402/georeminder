import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../services/firebase_service.dart';
import '../models/reminder_model.dart';

class ReminderRemoteDataSource {
  final FirebaseFirestore _firestore;

  ReminderRemoteDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.reminders);

  Stream<List<ReminderModel>> watch(String userId) {
    return _collection
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ReminderModel.fromFirestore(d.data(), d.id))
            .toList());
  }

  Future<List<ReminderModel>> fetchAll(String userId) async {
    final snap = await _collection
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .get();
    return snap.docs
        .map((d) => ReminderModel.fromFirestore(d.data(), d.id))
        .toList();
  }

  Future<ReminderModel?> fetch(String id) async {
    final snap = await _collection.doc(id).get();
    if (!snap.exists) return null;
    final data = snap.data();
    if (data == null) return null;
    return ReminderModel.fromFirestore(data, snap.id);
  }

  Future<void> save(ReminderModel reminder) async {
    await _collection.doc(reminder.id).set(reminder.toFirestore());
  }

  Future<void> delete(String id) async {
    await _collection.doc(id).delete();
  }
}
