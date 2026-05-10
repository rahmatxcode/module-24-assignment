import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Real-Time Location Tracker"),
        backgroundColor: Colors.blue,
      ),
      body: Consumer<MapProvider>(
        builder: (context, provider, child) {
          return GoogleMap(
            initialCameraPosition: CameraPosition(
              // Use Bangladesh center as temporary position, will update when actual location arrives
              target: const LatLng(23.6850, 90.3563),
              zoom: 15,
            ),
            markers: provider.markers,
            polylines: provider.polylines,
            onMapCreated: provider.onMapCreated,
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
          );
        },
      ),
    );
  }
}
