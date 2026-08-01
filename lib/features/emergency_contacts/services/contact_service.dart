import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/contact_model.dart';

class ContactService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // Add Contact
  Future<void> addContact(ContactModel contact) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("contacts")
        .doc(contact.id)
        .set(contact.toMap());
  }

  // Get Contacts
  Stream<List<ContactModel>> getContacts() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("contacts")
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactModel.fromMap(doc.data()))
            .toList());
  }

  // Delete Contact
  Future<void> deleteContact(String id) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("contacts")
        .doc(id)
        .delete();
  }

  // Update Contact
  Future<void> updateContact(ContactModel contact) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("contacts")
        .doc(contact.id)
        .update(contact.toMap());
  }
}