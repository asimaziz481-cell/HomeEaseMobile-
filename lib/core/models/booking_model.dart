import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:homeease/core/utils/app_constants.dart';

class BookingModel {
  final String id;
  final String customerId;
  final String serviceProviderId;
  final String serviceType;
  final String status; // pending, confirmed, in_progress, completed, cancelled
  final DateTime scheduledDate;
  final String scheduledTime;
  final String pickupAddress;
  final String deliveryAddress;
  final double pickupLatitude;
  final double pickupLongitude;
  final double deliveryLatitude;
  final double deliveryLongitude;
  final String description;
  final List<String> images;
  final double estimatedCost;
  final double finalCost;
  final String paymentMethod;
  final String paymentStatus; // pending, paid, failed, refunded
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final String? cancellationReason;
  final Map<String, dynamic>? additionalInfo;
  final List<String>? requiredServices;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.serviceProviderId,
    required this.serviceType,
    required this.status,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.deliveryLatitude,
    required this.deliveryLongitude,
    required this.description,
    this.images = const [],
    required this.estimatedCost,
    required this.finalCost,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.cancellationReason,
    this.additionalInfo,
    this.requiredServices,
  });

  /// ✅ Factory constructor for Firestore Map
  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] ?? '',
      customerId: map['customerId'] ?? '',
      serviceProviderId: map['serviceProviderId'] ?? '',
      serviceType: map['serviceType'] ?? '',
      status: map['status'] ?? 'pending',

      scheduledDate: (map['scheduledDate'] != null)
          ? (map['scheduledDate'] as Timestamp).toDate()
          : DateTime.now(),
      scheduledTime: map['scheduledTime'] ?? '',

      pickupAddress: map['pickupAddress'] ?? '',
      deliveryAddress: map['deliveryAddress'] ?? '',

      pickupLatitude: (map['pickupLatitude'] is num)
          ? (map['pickupLatitude'] as num).toDouble()
          : 0.0,
      pickupLongitude: (map['pickupLongitude'] is num)
          ? (map['pickupLongitude'] as num).toDouble()
          : 0.0,
      deliveryLatitude: (map['deliveryLatitude'] is num)
          ? (map['deliveryLatitude'] as num).toDouble()
          : 0.0,
      deliveryLongitude: (map['deliveryLongitude'] is num)
          ? (map['deliveryLongitude'] as num).toDouble()
          : 0.0,

      description: map['description'] ?? '',
      images: map['images'] != null
          ? List<String>.from(map['images'] as List)
          : [],

      estimatedCost: (map['estimatedCost'] is num)
          ? (map['estimatedCost'] as num).toDouble()
          : 0.0,
      finalCost: (map['finalCost'] is num)
          ? (map['finalCost'] as num).toDouble()
          : 0.0,

      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',

      createdAt: (map['createdAt'] != null)
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: (map['updatedAt'] != null)
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),

      completedAt: (map['completedAt'] != null)
          ? (map['completedAt'] as Timestamp).toDate()
          : null,

      cancellationReason: map['cancellationReason'],
      additionalInfo: map['additionalInfo'] != null
          ? Map<String, dynamic>.from(map['additionalInfo'])
          : null,

      requiredServices: map['requiredServices'] != null
          ? List<String>.from(map['requiredServices'] as List)
          : null,
    );
  }

  /// ✅ Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'serviceProviderId': serviceProviderId,
      'serviceType': serviceType,
      'status': status,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'scheduledTime': scheduledTime,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'pickupLatitude': pickupLatitude,
      'pickupLongitude': pickupLongitude,
      'deliveryLatitude': deliveryLatitude,
      'deliveryLongitude': deliveryLongitude,
      'description': description,
      'images': images,
      'estimatedCost': estimatedCost,
      'finalCost': finalCost,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'cancellationReason': cancellationReason,
      'additionalInfo': additionalInfo,
      'requiredServices': requiredServices,
    };
  }

  /// ✅ Copy method for immutability
  BookingModel copyWith({
    String? id,
    String? customerId,
    String? serviceProviderId,
    String? serviceType,
    String? status,
    DateTime? scheduledDate,
    String? scheduledTime,
    String? pickupAddress,
    String? deliveryAddress,
    double? pickupLatitude,
    double? pickupLongitude,
    double? deliveryLatitude,
    double? deliveryLongitude,
    String? description,
    List<String>? images,
    double? estimatedCost,
    double? finalCost,
    String? paymentMethod,
    String? paymentStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? cancellationReason,
    Map<String, dynamic>? additionalInfo,
    List<String>? requiredServices,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      serviceProviderId: serviceProviderId ?? this.serviceProviderId,
      serviceType: serviceType ?? this.serviceType,
      status: status ?? this.status,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      pickupLatitude: pickupLatitude ?? this.pickupLatitude,
      pickupLongitude: pickupLongitude ?? this.pickupLongitude,
      deliveryLatitude: deliveryLatitude ?? this.deliveryLatitude,
      deliveryLongitude: deliveryLongitude ?? this.deliveryLongitude,
      description: description ?? this.description,
      images: images ?? this.images,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      finalCost: finalCost ?? this.finalCost,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      requiredServices: requiredServices ?? this.requiredServices,
    );
  }

  bool get isPending => status == AppConstants.pending;
  bool get isConfirmed => status == AppConstants.confirmed;
  bool get isInProgress => status == AppConstants.inProgress;
  bool get isCompleted => status == AppConstants.completed;
  bool get isCancelled => status == AppConstants.cancelled;

  bool get isUpcoming {
    final now = DateTime.now();
    return scheduledDate.isAfter(now) && !isCompleted && !isCancelled;
  }

  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.year == now.year &&
        scheduledDate.month == now.month &&
        scheduledDate.day == now.day;
  }

  Duration get duration {
    if (completedAt != null) {
      return completedAt!.difference(createdAt);
    }
    return DateTime.now().difference(createdAt);
  }

  @override
  String toString() =>
      'BookingModel(id: $id, status: $status, serviceType: $serviceType)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingModel && runtimeType == other.runtimeType && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
