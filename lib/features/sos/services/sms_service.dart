import 'package:flutter_sms/flutter_sms.dart';

class SmsService {
  static Future<void> sendSOS({
    required List<String> numbers,
    required String message,
  }) async {
    try {
      await sendSMS(
        message: message,
        recipients: numbers,
      );
    } catch (e) {
      throw Exception("SMS Failed: $e");
    }
  }
}