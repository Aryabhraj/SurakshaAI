import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/sos_history_model.dart';

class HistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // Save SOS History
  Future<void> saveHistory(SosHistoryModel history) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("sos_history")
        .doc(history.id)
        .set(history.toMap());
  }

  // Get SOS History
  Stream<List<SosHistoryModel>> getHistory() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("sos_history")
        .orderBy("date", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SosHistoryModel.fromMap(doc.data()))
              .toList(),
        );
  }

  // Delete One History Record
  Future<void> deleteHistory(String id) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("sos_history")
        .doc(id)
        .delete();
  }
}