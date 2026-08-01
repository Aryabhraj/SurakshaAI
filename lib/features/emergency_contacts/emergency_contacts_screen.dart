import 'package:flutter/material.dart';

import 'add_contact_screen.dart';
import 'models/contact_model.dart';
import 'services/contact_service.dart';

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ContactService service = ContactService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency Contacts"),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddContactScreen(),
            ),
          );
        },
      ),

      body: StreamBuilder<List<ContactModel>>(
        stream: service.getContacts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "No Emergency Contacts Added",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final contacts = snapshot.data!;

          return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.red,
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(contact.name),
                  subtitle: Text(
                    "${contact.phone}\n${contact.relation}",
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () async {
                      await service.deleteContact(contact.id);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}