import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static LocationService? _instance;
  LocationService._internal();
  
  static LocationService get instance {
    _instance ??= LocationService._internal();
    return _instance!;
  }

  StreamSubscription<Position>? _positionStream;
  Position? _currentPosition;
  String? _currentAddress;

  Position? get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;

  // Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Check location permissions
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  // Request location permissions
  Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    
    return permission;
  }

  // Get current location once
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (kDebugMode) print('Location services are disabled.');
        return null;
      }

      // Check permissions
      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          if (kDebugMode) print('Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (kDebugMode) print('Location permissions are permanently denied');
        return null;
      }

      // Get location
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get address from coordinates
      if (_currentPosition != null) {
        await _updateAddressFromPosition(_currentPosition!);
      }

      return _currentPosition;
    } catch (e) {
      if (kDebugMode) print('Error getting location: $e');
      return null;
    }
  }

  // Start listening to location changes
  Future<bool> startLocationTracking({
    required Function(Position) onLocationUpdate,
    Function(String)? onAddressUpdate,
  }) async {
    try {
      final permission = await requestPermission();
      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        return false;
      }

      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      );

      _positionStream = Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).listen((Position position) async {
        _currentPosition = position;
        onLocationUpdate(position);

        // Update address if callback provided
        if (onAddressUpdate != null) {
          await _updateAddressFromPosition(position);
          if (_currentAddress != null) {
            onAddressUpdate(_currentAddress!);
          }
        }
      });

      return true;
    } catch (e) {
      if (kDebugMode) print('Error starting location tracking: $e');
      return false;
    }
  }

  // Stop location tracking
  void stopLocationTracking() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  // Get address from coordinates
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        return '${place.street}, ${place.locality}, ${place.administrativeArea} ${place.postalCode}';
      }
    } catch (e) {
      if (kDebugMode) print('Error getting address: $e');
    }
    return null;
  }

  // Get coordinates from address
  Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        Location location = locations.first;
        return Position(
          latitude: location.latitude,
          longitude: location.longitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error getting coordinates: $e');
    }
    return null;
  }

  // Calculate distance between two points in meters
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  // Calculate estimated time to destination (in minutes)
  // Assumes average speed of 30 km/h in city
  int calculateEstimatedTime(double distanceInMeters) {
    const double averageSpeedKmh = 30.0;
    const double averageSpeedMs = averageSpeedKmh * 1000 / 3600; // Convert to m/s
    final double timeInSeconds = distanceInMeters / averageSpeedMs;
    return (timeInSeconds / 60).round(); // Convert to minutes
  }

  // Private method to update address from position
  Future<void> _updateAddressFromPosition(Position position) async {
    final address = await getAddressFromCoordinates(
      position.latitude,
      position.longitude,
    );
    _currentAddress = address;
  }

  // Clean up resources
  void dispose() {
    stopLocationTracking();
  }
}

// Location permission helper widget
class LocationPermissionWrapper extends StatefulWidget {
  final Widget child;
  final Widget? noPermissionChild;

  const LocationPermissionWrapper({
    super.key,
    required this.child,
    this.noPermissionChild,
  });

  @override
  State<LocationPermissionWrapper> createState() => _LocationPermissionWrapperState();
}

class _LocationPermissionWrapperState extends State<LocationPermissionWrapper> {
  LocationPermission? _permission;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final permission = await LocationService.instance.checkPermission();
    setState(() {
      _permission = permission;
      _isLoading = false;
    });
  }

  Future<void> _requestPermission() async {
    setState(() => _isLoading = true);
    final permission = await LocationService.instance.requestPermission();
    setState(() {
      _permission = permission;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_permission == LocationPermission.denied ||
        _permission == LocationPermission.deniedForever) {
      return widget.noPermissionChild ?? _buildPermissionRequest(context);
    }

    return widget.child;
  }

  Widget _buildPermissionRequest(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Location Permission Required',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This app needs location access to provide delivery tracking and navigation features.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_permission != LocationPermission.deniedForever)
              ElevatedButton.icon(
                onPressed: _requestPermission,
                icon: const Icon(Icons.location_on),
                label: const Text('Grant Permission'),
              )
            else
              Column(
                children: [
                  Text(
                    'Permission permanently denied. Please enable location access in your device settings.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Geolocator.openAppSettings();
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text('Open Settings'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}