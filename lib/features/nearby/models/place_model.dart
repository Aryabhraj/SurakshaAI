class PlaceModel {
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distance;
  final String city;
  final String category;

  const PlaceModel({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.city,
    required this.category,
  });

  String get distanceText {
    if (distance < 1000) {
      return "${distance.toStringAsFixed(0)} m";
    }

    return "${(distance / 1000).toStringAsFixed(1)} km";
  }
}