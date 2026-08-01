import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'sos_service.dart';

class ShakeDetectorService {
  static StreamSubscription<AccelerometerEvent>? _subscription;

  static DateTime? _lastShakeTime;

  static void startListening(BuildContext context) {
    stopListening();

    _subscription = accelerometerEventStream().listen((event) async {
      double gX = event.x / 9.8;
      double gY = event.y / 9.8;
      double gZ = event.z / 9.8;

      double gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

      if (gForce > 2.7) {
        if (_lastShakeTime != null &&
            DateTime.now().difference(_lastShakeTime!) <
                const Duration(seconds: 2)) {
          return;
        }

        _lastShakeTime = DateTime.now();

        if (!context.mounted) return;

        final bool? confirm = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text("🚨 Shake Detected"),
              content: const Text(
                "Do you want to activate SOS?",
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text("NO"),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text("YES"),
                ),
              ],
            );
          },
        );

        if (confirm == true) {
          try {
            await SosService.activateSOS();

            if (!context.mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("✅ SOS Activated"),
                backgroundColor: Colors.green,
              ),
            );
          } catch (e) {
            if (!context.mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.toString()),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    });
  }

  static void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }
}