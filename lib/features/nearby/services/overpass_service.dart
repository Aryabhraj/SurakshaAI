import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place_model.dart';

import 'package:geolocator/geolocator.dart';

import 'package:flutter/foundation.dart';

class OverpassService {
  static Future<List<PlaceModel>> searchNearby({
    required double latitude,
    required double longitude,
    required String amenity,
    int radius = 5000,
  }) async {
    final query = """
[out:json][timeout:25];
(
  node["amenity"="$amenity"](around:$radius,$latitude,$longitude);
  way["amenity"="$amenity"](around:$radius,$latitude,$longitude);
  relation["amenity"="$amenity"](around:$radius,$latitude,$longitude);
);
out center tags;
""";

    final response = await http.post(
      Uri.parse("https://overpass-api.de/api/interpreter"),
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: {
        "data": query,
      },
    );

    debugPrint("Status Code: ${response.statusCode}");
debugPrint(response.body);

    if (response.statusCode != 200) {
      return [];
    }

    final data = jsonDecode(response.body);

    debugPrint("Elements Found: ${data["elements"]?.length}");

    final List elements = data["elements"] ?? [];

    List<PlaceModel> places = [];

    for (var e in elements) {
      final tags = e["tags"] ?? {};

      double lat =
          (e["lat"] ?? e["center"]?["lat"] ?? latitude).toDouble();

      double lon =
          (e["lon"] ?? e["center"]?["lon"] ?? longitude).toDouble();

      places.add(
        PlaceModel(
          name: tags["name"] ?? "Unknown",
          address:
              tags["addr:full"] ??
              tags["addr:street"] ??
              "Address Not Available",
          latitude: lat,
          longitude: lon,
          distance: Geolocator.distanceBetween(
  latitude,
  longitude,
  lat,
  lon,
),
          city: tags["addr:city"] ?? "",
          category: amenity,
        ),
      );
    }

    places.sort((a, b) => a.distance.compareTo(b.distance));

    return places;
  }
}