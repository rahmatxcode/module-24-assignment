import 'package:location/location.dart';

class LocationService {
  final Location _location = Location();

  Future<bool> checkPermissions() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        return false;
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return false;
      }
    }

    return true;
  }

  Future<LocationData?> getCurrentLocation() async {
    try {
      // Configure for high accuracy with timeout
      await _location.changeSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
      );

      // Get location with a timeout
      final locationData = await _location.getLocation().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Location fetch timeout - GPS may not be available');
        },
      );

      // Validate the location coordinates
      if (locationData.latitude == null || locationData.longitude == null) {
        throw Exception('Location coordinates are null');
      }

      return locationData;
    } catch (e) {
      return null;
    }
  }

  Stream<LocationData> get locationStream {
    // Configure location settings for continuous tracking with high accuracy
    _location.changeSettings(
      interval: 5000,
      accuracy: LocationAccuracy.high,
      distanceFilter: 0, // Update on every change, no distance filter
    );
    return _location.onLocationChanged;
  }
}
