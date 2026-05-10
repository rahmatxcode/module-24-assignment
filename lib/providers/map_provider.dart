import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import '../services/location_service.dart';

class MapProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();

  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final List<LatLng> _polylineCoordinates = [];

  Set<Marker> get markers => _markers;
  Set<Polyline> get polylines => _polylines;

  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _startTracking();
  }

  Future<void> _startTracking() async {
    bool hasPermission = await _locationService.checkPermissions();
    if (!hasPermission) {
      return;
    }

    // Get initial location with retries
    LocationData? initialLocation;
    int attempts = 0;
    const maxAttempts = 3;

    while (initialLocation == null && attempts < maxAttempts) {
      attempts++;
      initialLocation = await _locationService.getCurrentLocation();

      if (initialLocation == null) {
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    if (initialLocation?.latitude != null &&
        initialLocation?.longitude != null) {
      LatLng initialPos = LatLng(
        initialLocation!.latitude!,
        initialLocation.longitude!,
      );
      _updateUI(initialPos);
    } else {
      return;
    }

    // Then listen for ongoing location updates
    _locationService.locationStream.listen((locationData) {
      if (locationData.latitude != null && locationData.longitude != null) {
        LatLng currentPos = LatLng(
          locationData.latitude!,
          locationData.longitude!,
        );
        _updateUI(currentPos);
      }
    }, onError: (error) {});
  }

  void _updateUI(LatLng pos) {
    // 1. Update Polyline coordinates
    _polylineCoordinates.add(pos);
    _polylines.clear();
    _polylines.add(
      Polyline(
        polylineId: const PolylineId("path"),
        points: _polylineCoordinates,
        color: Colors.blue,
        width: 5,
      ),
    );

    // 2. Update Marker with InfoWindow
    _markers.clear();
    _markers.add(
      Marker(
        markerId: const MarkerId("current_location"),
        position: pos,
        infoWindow: InfoWindow(
          title: "My current location",
          snippet: "${pos.latitude}, ${pos.longitude}",
        ),
      ),
    );

    // 3. Smooth Camera Animation
    _mapController?.animateCamera(CameraUpdate.newLatLng(pos));

    notifyListeners();
  }
}
