import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String customerId;
  final String serviceProviderId;
  final String serviceType;
  final String status;
  final double? finalCost;
  final DateTime scheduledDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final String? cancellationReason;
  final bool isCancelled;
  final bool isCompleted;

  BookingModel({
    required this.id,
    required this.customerId,
    required this.serviceProviderId,
    required this.serviceType,
    required this.status,
    required this.scheduledDate,
    required this.createdAt,
    this.finalCost,
    this.updatedAt,
    this.completedAt,
    this.cancellationReason,
    this.isCancelled = false,
    this.isCompleted = false,
  });

  /// ✅ Firestore se data map me convert karne ka method
  factory BookingModel.fromMap(Map<String, dynamic> data) {
    return BookingModel(
      id: data['id'] ?? '',
      customerId: data['customerId'] ?? '',
      serviceProviderId: data['serviceProviderId'] ?? '',
      serviceType: data['serviceType'] ?? '',
      status: data['status'] ?? '',
      scheduledDate: (data['scheduledDate'] is Timestamp)
          ? (data['scheduledDate'] as Timestamp).toDate()
          : DateTime.tryParse(data['scheduledDate'] ?? '') ?? DateTime.now(),
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(data['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: data['updatedAt'] == null
          ? null
          : (data['updatedAt'] is Timestamp)
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.tryParse(data['updatedAt'] ?? ''),
      completedAt: data['completedAt'] == null
          ? null
          : (data['completedAt'] is Timestamp)
          ? (data['completedAt'] as Timestamp).toDate()
          : DateTime.tryParse(data['completedAt'] ?? ''),
      finalCost: (data['finalCost'] != null)
          ? (data['finalCost'] as num).toDouble()
          : null,
      cancellationReason: data['cancellationReason'],
      isCancelled: data['isCancelled'] ?? false,
      isCompleted: data['isCompleted'] ?? false,
    );
  }

  /// ✅ Firestore me save karne ke liye map convert karna
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'serviceProviderId': serviceProviderId,
      'serviceType': serviceType,
      'status': status,
      'finalCost': finalCost,
      'scheduledDate': scheduledDate,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'completedAt': completedAt,
      'cancellationReason': cancellationReason,
      'isCancelled': isCancelled,
      'isCompleted': isCompleted,
    };
  }

  /// ✅ copyWith method for updating booking locally
  BookingModel copyWith({
    String? id,
    String? customerId,
    String? serviceProviderId,
    String? serviceType,
    String? status,
    double? finalCost,
    DateTime? scheduledDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? cancellationReason,
    bool? isCancelled,
    bool? isCompleted,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      serviceProviderId: serviceProviderId ?? this.serviceProviderId,
      serviceType: serviceType ?? this.serviceType,
      status: status ?? this.status,
      finalCost: finalCost ?? this.finalCost,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      isCancelled: isCancelled ?? this.isCancelled,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
