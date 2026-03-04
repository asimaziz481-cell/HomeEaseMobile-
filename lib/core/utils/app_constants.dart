import 'package:flutter/material.dart';

class AppConstants {
  // App Information
  static const String appName = 'HomeEase';
  static const String appVersion = '1.0.0';
  
  // Navigation
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  
  // API Configuration
  static const String baseUrl = 'https://api.homeease.com';
  static const String apiVersion = '/v1';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String serviceProvidersCollection = 'serviceProviders';
  static const String bookingsCollection = 'bookings';
  static const String reviewsCollection = 'reviews';
  static const String notificationsCollection = 'notifications';
  
  // Shared Preferences Keys
  static const String isFirstTimeKey = 'isFirstTime';
  static const String userTokenKey = 'userToken';
  static const String userDataKey = 'userData';
  static const String themeModeKey = 'themeMode';
  static const String languageKey = 'language';
  
  // Service Types
  static const String packersMovers = 'packers_movers';
  static const String mechanics = 'mechanics';
  static const String electricians = 'electricians';
  static const String technicians = 'technicians';
  
  // Booking Status
  static const String pending = 'pending';
  static const String confirmed = 'confirmed';
  static const String inProgress = 'in_progress';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  
  // User Types
  static const String customer = 'customer';
  static const String serviceProvider = 'service_provider';
  static const String admin = 'admin';
  
  // Payment Methods
  static const String cash = 'cash';
  static const String card = 'card';
  static const String upi = 'upi';
  static const String wallet = 'wallet';
  
  // Notification Types
  static const String bookingUpdate = 'booking_update';
  static const String serviceProviderUpdate = 'service_provider_update';
  static const String promotional = 'promotional';
  static const String system = 'system';
  
  // Map Configuration
  static const double defaultLatitude = 28.6139;
  static const double defaultLongitude = 77.2090;
  static const double defaultZoom = 15.0;
  
  // AI Model Configuration
  static const String estimationModelPath = 'assets/models/estimation_model.tflite';
  static const String estimationLabelsPath = 'assets/models/estimation_labels.txt';
  
  // Image Configuration
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'gif'];
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 20;
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;
  
  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 1);
  static const Duration locationCacheDuration = Duration(minutes: 5);
}

