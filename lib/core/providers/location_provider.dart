import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationProvider with ChangeNotifier {
  Position? _currentPosition;
  String? _currentAddress;
  bool _isLoading = false;
  String? _error;
  bool _locationPermissionGranted = false;

  // Getters
  Position? get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get locationPermissionGranted => _locationPermissionGranted;

  // Initialize location services
  Future<void> initialize() async {
    await _checkLocationPermission();
    if (_locationPermissionGranted) {
      await getCurrentLocation();
    }
  }

  // Check location permission
  Future<void> _checkLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _locationPermissionGranted = false;
          _setError('Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _locationPermissionGranted = false;
        _setError('Location permission permanently denied');
        return;
      }

      _locationPermissionGranted = true;
      notifyListeners();
    } catch (e) {
      _setError('Failed to check location permission: $e');
    }
  }

  // Get current location
  Future<void> getCurrentLocation() async {
    if (!_locationPermissionGranted) {
      await _checkLocationPermission();
      if (!_locationPermissionGranted) return;
    }

    _setLoading(true);
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      await _getAddressFromCoordinates(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );

      notifyListeners();
    } catch (e) {
      _setError('Failed to get current location: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get address from coordinates
  Future<void> _getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        _currentAddress =
        '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      }
    } catch (e) {
      _setError('Failed to get address: $e');
    }
  }

  // ✅ Get coordinates from address (fixed)
  Future<Map<String, double>?> getCoordinatesFromAddress(String address) async {
    _setLoading(true);
    try {
      List<Location> locations = await locationFromAddress(address);

      if (locations.isNotEmpty) {
        Location location = locations[0];
        return {
          'latitude': location.latitude,
          'longitude': location.longitude,
        };
      }
    } catch (e) {
      _setError('Failed to get coordinates from address: $e');
    } finally {
      _setLoading(false);
    }
    return null;
  }

  // Calculate distance between two points (meters)
  double calculateDistance({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  // Calculate distance in kilometers
  double calculateDistanceInKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    return calculateDistance(
      startLatitude: startLatitude,
      startLongitude: startLongitude,
      endLatitude: endLatitude,
      endLongitude: endLongitude,
    ) / 1000; // meters → kilometers
  }

  // Get nearby locations within radius
  List<Map<String, dynamic>> getNearbyLocations({
    required List<Map<String, dynamic>> locations,
    required double radiusInKm,
    double? currentLatitude,
    double? currentLongitude,
  }) {
    final currentLat = currentLatitude ?? _currentPosition?.latitude;
    final currentLng = currentLongitude ?? _currentPosition?.longitude;

    if (currentLat == null || currentLng == null) return [];

    return locations.where((location) {
      final distance = calculateDistanceInKm(
        startLatitude: currentLat,
        startLongitude: currentLng,
        endLatitude: location['latitude'] ?? 0.0,
        endLongitude: location['longitude'] ?? 0.0,
      );
      return distance <= radiusInKm;
    }).toList();
  }

  // Helpers
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void updateCurrentPosition(Position position) {
    _currentPosition = position;
    notifyListeners();
  }

  void updateCurrentAddress(String address) {
    _currentAddress = address;
    notifyListeners();
  }

  void clearLocationData() {
    _currentPosition = null;
    _currentAddress = null;
    _locationPermissionGranted = false;
    notifyListeners();
  }
}
