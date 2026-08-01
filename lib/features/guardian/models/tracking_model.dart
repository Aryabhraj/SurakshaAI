import 'package:cloud_firestore/cloud_firestore.dart';

class TrackingModel {
  final String userId;
  final double latitude;
  final double longitude;
  final bool isTracking;
  final Timestamp updatedAt;

  const TrackingModel({
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.isTracking,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "latitude": latitude,
      "longitude": longitude,
      "isTracking": isTracking,
      "updatedAt": updatedAt,
    };
  }

  factory TrackingModel.fromMap(Map<String, dynamic> map) {
    return TrackingModel(
      userId: map["userId"] ?? "",
      latitude: (map["latitude"] as num).toDouble(),
      longitude: (map["longitude"] as num).toDouble(),
      isTracking: map["isTracking"] ?? false,
      updatedAt: map["updatedAt"] ?? Timestamp.now(),
    );
  }
}