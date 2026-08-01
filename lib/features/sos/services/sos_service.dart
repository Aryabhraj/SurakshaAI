import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../emergency_contacts/models/contact_model.dart';
import '../../guardian/services/location_stream_service.dart';

import '../models/sos_history_model.dart';
import 'call_service.dart';
import 'history_service.dart';
import 'location_service.dart';
import 'sms_service.dart';

class SosService {
  static Future<void> activateSOS() async {
    try {
      print("🚨 SOS Activated");

      // =========================
      // Guardian Live Tracking
      // =========================
      print("▶ Starting Guardian Tracking...");
      await LocationStreamService.startTracking();
      print("✅ Guardian Tracking Started");

      // =========================
      // Current User
      // =========================
      final uid = FirebaseAuth.instance.currentUser!.uid;
      print("👤 Current UID : $uid");

      // =========================
      // Current Location
      // =========================
      final location = await LocationService.getCurrentLocation();

      final double latitude = location.latitude;
      final double longitude = location.longitude;

      print("📍 Current Location : $latitude , $longitude");

      final String mapLink =
          "https://maps.google.com/?q=$latitude,$longitude";

      // =========================
      // Emergency Contacts
      // =========================
      final snapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("contacts")
          .get();

      List<String> numbers = [];

      for (var doc in snapshot.docs) {
        ContactModel contact = ContactModel.fromMap(doc.data());
        numbers.add(contact.phone);
      }

      print("📱 Contacts Found : ${numbers.length}");

      if (numbers.isEmpty) {
        throw Exception("No Emergency Contact Found");
      }

      String message = """
🚨 SOS ALERT 🚨

I am in danger.

Please help me immediately.

My Current Location:

$mapLink

Sent from SurakshaAI
""";

      // =========================
      // Send SMS
      // =========================
      print("📨 Sending SMS...");
      await SmsService.sendSOS(
        numbers: numbers,
        message: message,
      );
      print("✅ SMS Sent");

      // =========================
      // Call 112
      // =========================
      print("📞 Calling 112...");
      await CallService.call112();

      // =========================
      // Save History
      // =========================
      final history = SosHistoryModel(
        id: const Uuid().v4(),
        date: DateFormat("dd-MM-yyyy").format(DateTime.now()),
        time: DateFormat("hh:mm a").format(DateTime.now()),
        latitude: latitude,
        longitude: longitude,
        mapLink: mapLink,
        status: "SMS Sent",
      );

      await HistoryService().saveHistory(history);

      print("✅ SOS History Saved");
    } catch (e) {
      print("❌ SOS ERROR : $e");
      rethrow;
    }
  }
}