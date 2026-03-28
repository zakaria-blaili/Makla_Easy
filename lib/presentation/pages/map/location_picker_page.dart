import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:makla_easy/core/constants/map_styles.dart';
import 'package:makla_easy/core/utils/location_service.dart';
import 'package:makla_easy/presentation/providers/location_provider.dart';

class LocationPickerPage extends ConsumerStatefulWidget {
  const LocationPickerPage({super.key});

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends ConsumerState<LocationPickerPage> {
  GoogleMapController? _mapController;
  LatLng _selectedPosition = const LatLng(36.7525, 3.0420); // Default: Algiers
  String _address = "Fetching your location...";
  bool _isLoadingLocation = true;
  bool _isFetchingGPS = false;

  @override
  void initState() {
    super.initState();
    // Read cached coordinates synchronously so the FIRST render of GoogleMap has the correct initialCameraPosition
    final savedCoords = ref.read(locationCoordinatesProvider);
    if (savedCoords != null) {
      _selectedPosition = savedCoords;
      _isLoadingLocation = false;
      _updateAddress(savedCoords);
    } else {
      _fetchCurrentLocation();
    }
  }

  Future<void> _fetchCurrentLocation() async {
    setState(() => _isFetchingGPS = true);
    
    final position = await LocationService.getCurrentLocation();
    
    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() => _selectedPosition = latLng);
      _updateAddress(latLng);

      if (_mapController != null) {
        _mapController!.animateCamera(CameraUpdate.newLatLngZoom(latLng, 14));
      }
    } else {
      // If permission denied or disabled, fallback to default
      setState(() => _address = "Tap on map to choose location");
      _updateAddress(_selectedPosition);
    }
    
    if (mounted) {
      setState(() {
        _isLoadingLocation = false;
        _isFetchingGPS = false;
      });
    }
  }

  Future<void> _updateAddress(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        if (mounted) {
          setState(() {
            _address =
                "${place.locality ?? ''}, ${place.subLocality ?? ''}, ${place.country ?? ''}";
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _address = "Unable to fetch address");
    }
  }

  void _onMapTapped(LatLng position) {
    setState(() => _selectedPosition = position);
    _updateAddress(position);
  }
  
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      controller.setMapStyle(MapStyles.darkStyle);
    }
    // Ensures the map controller catches up with _selectedPosition in case it was created AFTER _fetchCurrentLocation completed
    controller.moveCamera(CameraUpdate.newLatLngZoom(_selectedPosition, 14));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(title: const Text("Choose Location")),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                GoogleMap(
                  onMapCreated: _onMapCreated,
                  onTap: _onMapTapped,
                  initialCameraPosition: CameraPosition(
                    target: _selectedPosition,
                    zoom: 14,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false, 
                  markers: {
                    Marker(
                      markerId: const MarkerId("selected"),
                      position: _selectedPosition,
                    ),
                  },
                ),
                if (_isLoadingLocation)
                  Container(
                    color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.8),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  _address,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(locationCoordinatesProvider.notifier).state = _selectedPosition;
                    Navigator.pop(context, _address);
                  },
                  icon: const Icon(Icons.check),
                  label: const Text("Confirm Location"),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: _isFetchingGPS ? null : () => _fetchCurrentLocation(),
        child: _isFetchingGPS 
            ? const SizedBox(
                height: 20, 
                width: 20, 
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Icon(Icons.my_location, color: Colors.white),
      ),
    );
  }
}
