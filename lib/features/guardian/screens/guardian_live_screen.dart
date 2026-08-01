import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class GuardianLiveScreen extends StatefulWidget {
  final String userId;

  const GuardianLiveScreen({
    super.key,
    required this.userId,
  });

  @override
  State<GuardianLiveScreen> createState() => _GuardianLiveScreenState();
}

class _GuardianLiveScreenState extends State<GuardianLiveScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Guardian Live Tracking"),
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("tracking")
            .doc(widget.userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.data!.exists) {
            return const Center(
              child: Text("Tracking Not Started"),
            );
          }

          final data =
              snapshot.data!.data() as Map<String, dynamic>;

          final double latitude =
              (data["latitude"] as num).toDouble();

          final double longitude =
              (data["longitude"] as num).toDouble();

          final bool tracking =
              data["isTracking"] ?? false;

          final LatLng currentLocation = LatLng(
            latitude,
            longitude,
          );

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _mapController.move(currentLocation, 16);
          });

          return Column(
            children: [

              Container(
                width: double.infinity,
                color: tracking ? Colors.green : Colors.red,
                padding: const EdgeInsets.all(12),
                child: Text(
                  tracking
                      ? "🟢 LIVE Tracking"
                      : "🔴 Offline",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),

              Expanded(
                child: FlutterMap(
                  mapController: _mapController,

                  options: MapOptions(
                    initialCenter: currentLocation,
                    initialZoom: 16,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),

                  children: [

                    TileLayer(
                      urlTemplate:
                          "https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png",
                      userAgentPackageName:
                          "com.example.suraksha_ai",
                    ),

                    MarkerLayer(
                      markers: [

                        Marker(
                          point: currentLocation,
                          width: 80,
                          height: 80,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 45,
                          ),
                        ),

                      ],
                    ),

                  ],
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    Text(
                      "Latitude : ${latitude.toStringAsFixed(6)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Longitude : ${longitude.toStringAsFixed(6)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  ],
                ),
              ),

            ],
          );
        },
      ),
    );
  }
}