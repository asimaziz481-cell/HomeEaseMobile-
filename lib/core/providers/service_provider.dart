import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:homeease/core/models/service_provider_model.dart';
import 'package:homeease/core/utils/app_constants.dart';

class ServiceProviderProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ServiceProviderModel> _serviceProviders = [];
  ServiceProviderModel? _selectedServiceProvider;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ServiceProviderModel> get serviceProviders => _serviceProviders;
  ServiceProviderModel? get selectedServiceProvider => _selectedServiceProvider;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load all service providers
  Future<void> loadServiceProviders() async {
    _setLoading(true);
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .where('isVerified', isEqualTo: true)
          .orderBy('rating', descending: true)
          .get();

      _serviceProviders = querySnapshot.docs
          .map((doc) => ServiceProviderModel.fromMap(doc.data())) // ✅ fixed with !
          .toList();

      notifyListeners();
    } catch (e) {
      _setError('Failed to load service providers: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load service providers by type
  Future<void> loadServiceProvidersByType(String serviceType) async {
    _setLoading(true);
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .where('serviceType', isEqualTo: serviceType)
          .where('isVerified', isEqualTo: true)
          .orderBy('rating', descending: true)
          .get();

      _serviceProviders = querySnapshot.docs
          .map((doc) => ServiceProviderModel.fromMap(doc.data())) // ✅ fixed
          .toList();

      notifyListeners();
    } catch (e) {
      _setError('Failed to load service providers: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load nearby service providers
  Future<void> loadNearbyServiceProviders({
    required double latitude,
    required double longitude,
    required double radiusInKm,
    String? serviceType,
  }) async {
    _setLoading(true);
    try {
      Query query = _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .where('isVerified', isEqualTo: true);

      if (serviceType != null) {
        query = query.where('serviceType', isEqualTo: serviceType);
      }

      final querySnapshot = await query.get();

      _serviceProviders = querySnapshot.docs
          .map((doc) => ServiceProviderModel.fromMap(
        doc.data() as Map<String, dynamic>, // ✅ forced type cast fix
      ))

// ✅ fixed
          .where((provider) {
        final distance = _calculateDistance(
          latitude,
          longitude,
          provider.latitude,
          provider.longitude,
        );
        return distance <= radiusInKm;
      }).toList();

      // Sort by distance
      _serviceProviders.sort((a, b) {
        final distanceA = _calculateDistance(latitude, longitude, a.latitude, a.longitude);
        final distanceB = _calculateDistance(latitude, longitude, b.latitude, b.longitude);
        return distanceA.compareTo(distanceB);
      });

      notifyListeners();
    } catch (e) {
      _setError('Failed to load nearby service providers: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Create or update service provider
  Future<bool> createOrUpdateServiceProvider(ServiceProviderModel serviceProvider) async {
    _setLoading(true);
    try {
      await _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .doc(serviceProvider.id)
          .set(serviceProvider.toMap(), SetOptions(merge: true));

      final index = _serviceProviders.indexWhere((sp) => sp.id == serviceProvider.id);
      if (index != -1) {
        _serviceProviders[index] = serviceProvider;
      } else {
        _serviceProviders.add(serviceProvider);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to save service provider: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get service provider by ID
  Future<ServiceProviderModel?> getServiceProviderById(String id) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .doc(id)
          .get();

      if (doc.exists) {
        return ServiceProviderModel.fromMap(doc.data()!); // ✅ fixed
      }
      return null;
    } catch (e) {
      _setError('Failed to get service provider: $e');
      return null;
    }
  }

  // Update availability
  Future<bool> updateAvailability(String serviceProviderId, bool isAvailable) async {
    _setLoading(true);
    try {
      await _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .doc(serviceProviderId)
          .update({
        'isAvailable': isAvailable,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      final index = _serviceProviders.indexWhere((sp) => sp.id == serviceProviderId);
      if (index != -1) {
        _serviceProviders[index] = _serviceProviders[index].copyWith(
          isAvailable: isAvailable,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update availability: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update rating
  Future<bool> updateRating(String serviceProviderId, double newRating, int totalReviews) async {
    _setLoading(true);
    try {
      await _firestore
          .collection(AppConstants.serviceProvidersCollection)
          .doc(serviceProviderId)
          .update({
        'rating': newRating,
        'totalReviews': totalReviews,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      final index = _serviceProviders.indexWhere((sp) => sp.id == serviceProviderId);
      if (index != -1) {
        _serviceProviders[index] = _serviceProviders[index].copyWith(
          rating: newRating,
          totalReviews: totalReviews,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update rating: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  void setSelectedServiceProvider(ServiceProviderModel? serviceProvider) {
    _selectedServiceProvider = serviceProvider;
    notifyListeners();
  }

  List<ServiceProviderModel> get availableServiceProviders =>
      _serviceProviders.where((sp) => sp.isAvailable).toList();

  List<ServiceProviderModel> getHighRatedServiceProviders(double minRating) =>
      _serviceProviders.where((sp) => sp.rating >= minRating).toList();

  List<ServiceProviderModel> searchServiceProviders(String query) {
    if (query.isEmpty) return _serviceProviders;
    final lowercaseQuery = query.toLowerCase();
    return _serviceProviders.where((sp) {
      return sp.businessName.toLowerCase().contains(lowercaseQuery) ||
          sp.description.toLowerCase().contains(lowercaseQuery) ||
          sp.services.any((s) => s.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371;
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) * math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) => degrees * (math.pi / 180);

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

  void clearServiceProviders() {
    _serviceProviders.clear();
    _selectedServiceProvider = null;
    notifyListeners();
  }
}
