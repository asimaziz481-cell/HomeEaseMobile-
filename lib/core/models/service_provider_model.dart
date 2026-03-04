import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceProviderModel {
  final String id;
  final String userId;
  final String serviceType; // packers_movers, mechanics, electricians, technicians
  final String businessName;
  final String description;
  final List<String> services; // List of specific services offered
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final String email;
  final List<String> images;
  final List<String> documents; // License, certificates, etc.
  final double rating;
  final int totalReviews;
  final double hourlyRate;
  final double minimumCharge;
  final List<String> workingHours; // ["09:00-18:00", "Monday-Friday"]
  final bool isAvailable;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? additionalInfo;

  ServiceProviderModel({
    required this.id,
    required this.userId,
    required this.serviceType,
    required this.businessName,
    required this.description,
    required this.services,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.email,
    this.images = const [],
    this.documents = const [],
    this.rating = 0.0,
    this.totalReviews = 0,
    required this.hourlyRate,
    required this.minimumCharge,
    required this.workingHours,
    this.isAvailable = true,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
    this.additionalInfo,
  });

  factory ServiceProviderModel.fromMap(Map<String, dynamic> map) {
    return ServiceProviderModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      serviceType: map['serviceType'] ?? '',
      businessName: map['businessName'] ?? '',
      description: map['description'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      address: map['address'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      documents: List<String>.from(map['documents'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      hourlyRate: (map['hourlyRate'] ?? 0.0).toDouble(),
      minimumCharge: (map['minimumCharge'] ?? 0.0).toDouble(),
      workingHours: List<String>.from(map['workingHours'] ?? []),
      isAvailable: map['isAvailable'] ?? true,
      isVerified: map['isVerified'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      additionalInfo: map['additionalInfo'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'serviceType': serviceType,
      'businessName': businessName,
      'description': description,
      'services': services,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'email': email,
      'images': images,
      'documents': documents,
      'rating': rating,
      'totalReviews': totalReviews,
      'hourlyRate': hourlyRate,
      'minimumCharge': minimumCharge,
      'workingHours': workingHours,
      'isAvailable': isAvailable,
      'isVerified': isVerified,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'additionalInfo': additionalInfo,
    };
  }

  ServiceProviderModel copyWith({
    String? id,
    String? userId,
    String? serviceType,
    String? businessName,
    String? description,
    List<String>? services,
    String? address,
    double? latitude,
    double? longitude,
    String? phone,
    String? email,
    List<String>? images,
    List<String>? documents,
    double? rating,
    int? totalReviews,
    double? hourlyRate,
    double? minimumCharge,
    List<String>? workingHours,
    bool? isAvailable,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? additionalInfo,
  }) {
    return ServiceProviderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      serviceType: serviceType ?? this.serviceType,
      businessName: businessName ?? this.businessName,
      description: description ?? this.description,
      services: services ?? this.services,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      images: images ?? this.images,
      documents: documents ?? this.documents,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      minimumCharge: minimumCharge ?? this.minimumCharge,
      workingHours: workingHours ?? this.workingHours,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  bool get isWorking {
    final now = DateTime.now();
    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final currentDay = now.weekday;
    
    for (String workingHour in workingHours) {
      if (workingHour.contains('Monday-Friday') && currentDay >= 1 && currentDay <= 5) {
        // Check time range for weekdays
        final timeRange = workingHour.split(',')[0];
        if (_isTimeInRange(currentTime, timeRange)) {
          return true;
        }
      } else if (workingHour.contains('Saturday') && currentDay == 6) {
        final timeRange = workingHour.split(',')[0];
        if (_isTimeInRange(currentTime, timeRange)) {
          return true;
        }
      } else if (workingHour.contains('Sunday') && currentDay == 7) {
        final timeRange = workingHour.split(',')[0];
        if (_isTimeInRange(currentTime, timeRange)) {
          return true;
        }
      }
    }
    return false;
  }

  bool _isTimeInRange(String currentTime, String timeRange) {
    final times = timeRange.split('-');
    if (times.length != 2) return false;
    
    final startTime = times[0].trim();
    final endTime = times[1].trim();
    
    return currentTime.compareTo(startTime) >= 0 && currentTime.compareTo(endTime) <= 0;
  }

  @override
  String toString() {
    return 'ServiceProviderModel(id: $id, businessName: $businessName, serviceType: $serviceType, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServiceProviderModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

