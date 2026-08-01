import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/place_model.dart';
import '../services/location_service.dart';
import '../services/overpass_service.dart';
import '../widgets/place_card.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  bool loading = true;

  List<PlaceModel> police = [];
  List<PlaceModel> hospitals = [];
  List<PlaceModel> pharmacy = [];
  List<PlaceModel> clinics = [];

  @override
  void initState() {
    super.initState();
    loadPlaces();
  }

  Future<void> loadPlaces() async {
    setState(() {
      loading = true;
    });

    try {
      Position position =
          await LocationService.getCurrentLocation();

      police = await OverpassService.searchNearby(
        latitude: position.latitude,
        longitude: position.longitude,
        amenity: "police",
      );

      hospitals = await OverpassService.searchNearby(
        latitude: position.latitude,
        longitude: position.longitude,
        amenity: "hospital",
      );

      pharmacy = await OverpassService.searchNearby(
        latitude: position.latitude,
        longitude: position.longitude,
        amenity: "pharmacy",
      );

      clinics = await OverpassService.searchNearby(
        latitude: position.latitude,
        longitude: position.longitude,
        amenity: "clinic",
      );
    } catch (e) {
      debugPrint(e.toString());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Widget buildSection(
    String title,
    List<PlaceModel> places,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        if (places.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text("No nearby places found"),
              ),
            ),
          )
        else
          ...places.map(
            (e) => PlaceCard(
              place: e,
              icon: icon,
              color: color,
            ),
          ),
      ],
    );
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearby Safety Hub"),
        centerTitle: true,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadPlaces,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  buildSection(
                    "🚓 Nearby Police",
                    police,
                    Icons.local_police,
                    Colors.blue,
                  ),

                  const SizedBox(height: 25),

                  buildSection(
                    "🏥 Nearby Hospitals",
                    hospitals,
                    Icons.local_hospital,
                    Colors.red,
                  ),

                  const SizedBox(height: 25),

                  buildSection(
                    "💊 Nearby Pharmacy",
                    pharmacy,
                    Icons.local_pharmacy,
                    Colors.green,
                  ),

                  const SizedBox(height: 25),

                  buildSection(
                    "🩺 Nearby Clinics",
                    clinics,
                    Icons.medical_services,
                    Colors.orange,
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}