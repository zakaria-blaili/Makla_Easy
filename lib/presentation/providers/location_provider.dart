import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Holds the current user location (as a String for now).
final locationProvider = StateProvider<String>((ref) {
  return "Algiers, Algeria"; // default value
});

/// Holds the precise coordinates of the selected location to keep the map pin consistent.
final locationCoordinatesProvider = StateProvider<LatLng?>((ref) {
  return null;
});
