class SosHistoryModel {
  final String id;
  final String date;
  final String time;
  final double latitude;
  final double longitude;
  final String mapLink;
  final String status;

  SosHistoryModel({
    required this.id,
    required this.date,
    required this.time,
    required this.latitude,
    required this.longitude,
    required this.mapLink,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "date": date,
      "time": time,
      "latitude": latitude,
      "longitude": longitude,
      "mapLink": mapLink,
      "status": status,
    };
  }

  factory SosHistoryModel.fromMap(Map<String, dynamic> map) {
    return SosHistoryModel(
      id: map["id"] ?? "",
      date: map["date"] ?? "",
      time: map["time"] ?? "",
      latitude: (map["latitude"] ?? 0).toDouble(),
      longitude: (map["longitude"] ?? 0).toDouble(),
      mapLink: map["mapLink"] ?? "",
      status: map["status"] ?? "",
    );
  }
}