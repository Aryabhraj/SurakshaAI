import 'package:flutter/material.dart';

import '../models/sos_history_model.dart';
import '../services/history_service.dart';

class SosHistoryScreen extends StatelessWidget {
  SosHistoryScreen({super.key});

  final HistoryService historyService = HistoryService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SOS History"),
      ),
      body: StreamBuilder<List<SosHistoryModel>>(
        stream: historyService.getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "No SOS History Found",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final historyList = snapshot.data!;

          return ListView.builder(
            itemCount: historyList.length,
            itemBuilder: (context, index) {
              final item = historyList[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.red,
                    child: Icon(
                      Icons.warning,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    "${item.date} • ${item.time}",
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Latitude : ${item.latitude}"),
                      Text("Longitude : ${item.longitude}"),
                      const SizedBox(height: 5),
                      Text(
                        item.mapLink,
                        style: const TextStyle(
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text("Status : ${item.status}"),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () async {
                      await historyService.deleteHistory(item.id);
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