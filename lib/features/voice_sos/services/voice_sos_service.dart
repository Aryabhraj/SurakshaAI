import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../sos/services/sos_service.dart';

class VoiceSOSService {
  static final SpeechToText _speech = SpeechToText();

  static bool _isListening = false;

  static Future<void> startListening(BuildContext context) async {
    if (_isListening) return;

    bool available = await _speech.initialize();

    if (!available) {
      debugPrint("Speech Recognition Not Available");
      return;
    }

    _isListening = true;

    _speech.listen(
      listenMode: ListenMode.confirmation,
      partialResults: true,
      onResult: (result) async {
        final words = result.recognizedWords.toLowerCase();

        debugPrint("Voice : $words");

        if (words.contains("help") ||
            words.contains("save me") ||
            words.contains("emergency") ||
            words.contains("bachao") ||
            words.contains("bachao mujhe")) {
          _speech.stop();
          _isListening = false;

          if (!context.mounted) return;

          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text("🎤 Voice SOS"),
                content: const Text(
                  "Emergency voice command detected.\nActivate SOS?",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("NO"),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text("YES"),
                  ),
                ],
              );
            },
          );

          if (confirm == true) {
            await SosService.activateSOS();
          }

          startListening(context);
        }
      },
    );
  }

  static void stopListening() {
    _speech.stop();
    _isListening = false;
  }
}