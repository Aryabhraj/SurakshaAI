import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/place_model.dart';

class NearbyService {
  static const String apiKey =
      "0ea00e30460c4737908d6f081c535f54";

  static Future<List<PlaceModel>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    required List<String> categories,
  }) async {
    final url = Uri.parse(
      "https://api.geoapify.com/v2/places"
      "?categories=${categories.join(",")}"
      "&filter=circle:$longitude,$latitude,5000"
      "&bias=proximity:$longitude,$latitude"
      "&limit=20"
      "&apiKey=$apiKey",
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception(
        "Geoapify Error : ${response.statusCode}",
      );
    }

    print(url);
print(response.statusCode);
print(response.body);

    final json = jsonDecode(response.body);

    print("Features: ${json["features"]?.length}");

    final List features = json["features"] ?? [];

    return features.map((e) {
      final p = e["properties"];

      return PlaceModel(
        name: p["name"] ?? "Unknown",
        address: p["formatted"] ?? "Address Not Available",
        latitude: (p["lat"] as num).toDouble(),
        longitude: (p["lon"] as num).toDouble(),
        distance: (p["distance"] ?? 0).toDouble(),
        city: p["city"] ?? "",
        category: p["categories"]?.toString() ?? "",
      );
    }).toList();
  }
}