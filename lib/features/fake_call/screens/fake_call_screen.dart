import 'dart:async';

import 'package:flutter/material.dart';

import 'incoming_call_screen.dart';

class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  final TextEditingController callerController =
      TextEditingController(text: "Mom");

  int selectedTime = 10;

  void startFakeCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Incoming call in $selectedTime seconds...",
        ),
      ),
    );

    Timer(Duration(seconds: selectedTime), () {
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => IncomingCallScreen(
            callerName: callerController.text.trim().isEmpty
                ? "Unknown"
                : callerController.text.trim(),
          ),
        ),
      );
    });
  }

  Widget timerButton(int sec) {
    return ChoiceChip(
      label: Text("$sec sec"),
      selected: selectedTime == sec,
      onSelected: (_) {
        setState(() {
          selectedTime = sec;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fake Call"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            TextField(
              controller: callerController,
              decoration: const InputDecoration(
                labelText: "Caller Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Select Timer",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              children: [
                timerButton(10),
                timerButton(30),
                timerButton(60),
              ],
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: startFakeCall,
                icon: const Icon(Icons.call),
                label: const Text(
                  "Start Fake Call",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}