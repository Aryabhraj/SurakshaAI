import 'package:url_launcher/url_launcher.dart';

class CallService {
  static Future<void> call112() async {
    final Uri uri = Uri.parse("tel:112");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw Exception("Could not launch phone dialer");
    }
  }
}