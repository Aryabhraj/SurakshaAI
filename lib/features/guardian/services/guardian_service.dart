import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/tracking_model.dart';

class GuardianService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final FirebaseAuth _auth =
      FirebaseAuth.instance;

  static Future<void> updateLocation({
    required double latitude,
    required double longitude,
  }) async {
    final user = _auth.currentUser;

    // Debug
    print("Current User UID: ${user?.uid}");
    print("Uploading Location -> $latitude , $longitude");

    if (user == null) {
      print("User is NULL");
      return;
    }

    final tracking = TrackingModel(
      userId: user.uid,
      latitude: latitude,
      longitude: longitude,
      isTracking: true,
      updatedAt: Timestamp.now(),
    );

    await _firestore
        .collection("tracking")
        .doc(user.uid)
        .set(tracking.toMap());

    print("Location Uploaded Successfully");
  }

  static Future<void> stopTracking() async {
    final user = _auth.currentUser;

    if (user == null) return;

    print("Stopping Tracking");

    await _firestore
        .collection("tracking")
        .doc(user.uid)
        .set({
      "isTracking": false,
      "updatedAt": Timestamp.now(),
    }, SetOptions(merge: true));

    print("Tracking Stopped Successfully");
  }
}