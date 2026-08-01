import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'guardian_service.dart';

class LocationStreamService {
  static StreamSubscription<Position>? _subscription;

  static Future<void> startTracking() async {
    print("✅ startTracking() Called");

    // Purani stream band karo
    await _subscription?.cancel();
    _subscription = null;

    // Permission check
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      print("❌ Location Permission Denied");
      return;
    }

    print("✅ Location Permission Granted");

    const settings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 10,
    );

    _subscription = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen(
      (Position position) async {
        print(
          "📍 New Position -> ${position.latitude}, ${position.longitude}",
        );

        await GuardianService.updateLocation(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      },
      onError: (error) {
        print("❌ Location Stream Error: $error");
      },
    );

    print("✅ Location Stream Started");
  }

  static Future<void> stopTracking() async {
    print("🛑 stopTracking() Called");

    await _subscription?.cancel();
    _subscription = null;

    await GuardianService.stopTracking();

    print("🛑 Tracking Stopped");
  }
}