import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

class LocationService {
  static Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // 🔹 Check permission FIRST
      permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        debugPrint("Location permission denied");
        return null;
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint("Location permanently denied");
        return null;
      }

      // 🔹 Check if location services (GPS) are enabled AFTER getting permission
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint("Location services disabled");
        return null;
      }

      // 🔹 Get position safely
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      debugPrint("Location error: $e");
      return null;
    }
  }
}
