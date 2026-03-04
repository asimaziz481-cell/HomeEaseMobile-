import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:homeease/core/utils/app_constants.dart';

class AppProvider with ChangeNotifier {
  bool _isFirstTime = true;
  bool _isLoading = false;
  String _currentLanguage = 'en';
  ThemeMode _themeMode = ThemeMode.system;
  String? _error;

  // Getters
  bool get isFirstTime => _isFirstTime;
  bool get isLoading => _isLoading;
  String get currentLanguage => _currentLanguage;
  ThemeMode get themeMode => _themeMode;
  String? get error => _error;

  // Initialize app settings
  Future<void> initialize() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load first time status
      _isFirstTime = prefs.getBool(AppConstants.isFirstTimeKey) ?? true;
      
      // Load theme mode
      final themeIndex = prefs.getInt(AppConstants.themeModeKey) ?? 0;
      _themeMode = ThemeMode.values[themeIndex];
      
      // Load language
      _currentLanguage = prefs.getString(AppConstants.languageKey) ?? 'en';
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to initialize app: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Set first time status
  Future<void> setFirstTime(bool value) async {
    _isFirstTime = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.isFirstTimeKey, value);
    notifyListeners();
  }

  // Set theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.themeModeKey, mode.index);
    notifyListeners();
  }

  // Set language
  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.languageKey, language);
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Toggle theme
  void toggleTheme() {
    switch (_themeMode) {
      case ThemeMode.light:
        setThemeMode(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        setThemeMode(ThemeMode.system);
        break;
      case ThemeMode.system:
        setThemeMode(ThemeMode.light);
        break;
    }
  }

  // Reset app data
  Future<void> resetApp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isFirstTime = true;
    _currentLanguage = 'en';
    _themeMode = ThemeMode.system;
    _error = null;
    notifyListeners();
  }
}

