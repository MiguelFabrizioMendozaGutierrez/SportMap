import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/court.dart';

class CourtRepository {
  final _collection = FirebaseFirestore.instance.collection('canchas');
  Stream<List<Court>> watch() =>
      _collection.snapshots().map((s) => s.docs.map(Court.fromDoc).toList());
  Future<void> save(Court court) async {
    if (court.id.isEmpty) {
      await _collection.add({
        ...court.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _collection.doc(court.id).update(court.toMap());
    }
  }

  Future<void> delete(String id) => _collection.doc(id).delete();
}
