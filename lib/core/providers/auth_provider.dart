// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:homeease/core/models/user_model.dart';
// import 'package:homeease/core/utils/app_constants.dart';
//
// class AuthProvider with ChangeNotifier {
//   // Firebase ke bina simple variables
//   UserModel? _currentUser;
//   bool _isLoading = false;
//   String? _error;
//
//   // Getters
//   UserModel? get currentUser => _currentUser;
//   bool get isLoading => _isLoading;
//   String? get error => _error;
//   bool get isAuthenticated => _currentUser != null;
//
//   // Initialize auth state - Firebase ke bina simple
//   Future<void> initialize() async {
//     // Kuch seconds wait karein simulate karne ke liye
//     await Future.delayed(const Duration(seconds: 1));
//
//     // Check karein k user already logged in hai ya nahi
//     final prefs = await SharedPreferences.getInstance();
//     final savedUserId = prefs.getString(AppConstants.userTokenKey);
//
//     if (savedUserId != null) {
//       // Mock user data
//       _currentUser = UserModel(
//         id: savedUserId,
//         name: 'Demo User',
//         email: 'user@demo.com',
//         phone: '+1234567890',
//         userType: AppConstants.customer,
//         createdAt: DateTime.now(),
//         updatedAt: DateTime.now(),
//       );
//       notifyListeners();
//     }
//   }
//
//   // Sign up with email and password - Firebase ke bina
//   Future<bool> signUp({
//     required String name,
//     required String email,
//     required String phone,
//     required String password,
//     required String userType,
//   }) async {
//     _setLoading(true);
//
//     try {
//       // Simulate API call delay
//       await Future.delayed(const Duration(seconds: 2));
//
//       // Simple validation
//       if (email.isEmpty || password.isEmpty || name.isEmpty) {
//         _setError('Please fill all fields');
//         return false;
//       }
//
//       // Create mock user
//       final user = UserModel(
//         id: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
//         name: name,
//         email: email,
//         phone: phone,
//         userType: userType,
//         createdAt: DateTime.now(),
//         updatedAt: DateTime.now(),
//       );
//
//       _currentUser = user;
//       await _saveUserToken(user.id);
//       notifyListeners();
//       return true;
//
//     } catch (e) {
//       _setError('Sign up failed: $e');
//       return false;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   // Sign in with email and password - Firebase ke bina
//   Future<bool> signIn({
//     required String email,
//     required String password,
//   }) async {
//     _setLoading(true);
//
//     try {
//       // Simulate API call delay
//       await Future.delayed(const Duration(seconds: 2));
//
//       // Simple validation
//       if (email.isEmpty || password.isEmpty) {
//         _setError('Please enter email and password');
//         return false;
//       }
//
//       // Demo credentials check
//       if (password.length < 6) {
//         _setError('Password should be at least 6 characters');
//         return false;
//       }
//
//       // Create mock user
//       final user = UserModel(
//         id: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
//         name: email.split('@').first,
//         email: email,
//         phone: '+1234567890',
//         userType: AppConstants.customer,
//         createdAt: DateTime.now(),
//         updatedAt: DateTime.now(),
//       );
//
//       _currentUser = user;
//       await _saveUserToken(user.id);
//       notifyListeners();
//       return true;
//
//     } catch (e) {
//       _setError('Sign in failed: $e');
//       return false;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   // Sign in with phone number - Firebase ke bina simple
//   Future<bool> signInWithPhone({
//     required String phoneNumber,
//     required String verificationId,
//     required String smsCode,
//   }) async {
//     _setLoading(true);
//
//     try {
//       await Future.delayed(const Duration(seconds: 2));
//
//       if (smsCode.isEmpty) {
//         _setError('Please enter OTP');
//         return false;
//       }
//
//       // Create mock user for phone login
//       final user = UserModel(
//         id: 'mock_phone_user_${DateTime.now().millisecondsSinceEpoch}',
//         name: 'Phone User',
//         email: '',
//         phone: phoneNumber,
//         userType: AppConstants.customer,
//         createdAt: DateTime.now(),
//         updatedAt: DateTime.now(),
//       );
//
//       _currentUser = user;
//       await _saveUserToken(user.id);
//       notifyListeners();
//       return true;
//
//     } catch (e) {
//       _setError('Phone sign in failed: $e');
//       return false;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   // Send OTP for phone verification - Mock
//   Future<String?> sendOTP(String phoneNumber) async {
//     try {
//       await Future.delayed(const Duration(seconds: 1));
//       print('OTP sent to $phoneNumber: 123456'); // Demo OTP
//       return null; // Success
//     } catch (e) {
//       return 'Failed to send OTP: $e';
//     }
//   }
//
//   // Sign out
//   Future<void> signOut() async {
//     try {
//       _currentUser = null;
//       await _clearUserToken();
//       notifyListeners();
//     } catch (e) {
//       _setError('Sign out failed: $e');
//     }
//   }
//
//   // Update user profile - Simple
//   Future<bool> updateProfile({
//     String? name,
//     String? phone,
//     String? profileImage,
//     Map<String, dynamic>? preferences,
//   }) async {
//     if (_currentUser == null) return false;
//
//     _setLoading(true);
//
//     try {
//       await Future.delayed(const Duration(seconds: 1));
//
//       final updatedUser = _currentUser!.copyWith(
//         name: name ?? _currentUser!.name,
//         phone: phone ?? _currentUser!.phone,
//         profileImage: profileImage ?? _currentUser!.profileImage,
//         preferences: preferences ?? _currentUser!.preferences,
//         updatedAt: DateTime.now(),
//       );
//
//       _currentUser = updatedUser;
//       notifyListeners();
//       return true;
//
//     } catch (e) {
//       _setError('Failed to update profile: $e');
//       return false;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   // Save user token to preferences
//   Future<void> _saveUserToken(String userId) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(AppConstants.userTokenKey, userId);
//   }
//
//   // Clear user token from preferences
//   Future<void> _clearUserToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(AppConstants.userTokenKey);
//   }
//
//   // Set loading state
//   void _setLoading(bool loading) {
//     _isLoading = loading;
//     notifyListeners();
//   }
//
//   // Set error
//   void _setError(String error) {
//     _error = error;
//     notifyListeners();
//   }
//
//   // Clear error
//   void clearError() {
//     _error = null;
//     notifyListeners();
//   }
// }