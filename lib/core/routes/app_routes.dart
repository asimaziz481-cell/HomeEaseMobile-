import 'package:flutter/material.dart';
import 'package:homeease/features/auth/screens/login_screen.dart';
import 'package:homeease/features/auth/screens/register_screen.dart';
import 'package:homeease/features/auth/screens/phone_verification_screen.dart';
import 'package:homeease/features/auth/screens/forgot_password_screen.dart';
import 'package:homeease/features/splash/screens/splash_screen.dart';
import 'package:homeease/features/onboarding/screens/onboarding_screen.dart';
import 'package:homeease/features/home/screens/home_screen.dart';
import 'package:homeease/features/profile/screens/profile_screen.dart';
import 'package:homeease/features/profile/screens/edit_profile_screen.dart';
import 'package:homeease/features/services/screens/service_list_screen.dart';
import 'package:homeease/features/services/screens/service_detail_screen.dart';
import 'package:homeease/features/booking/screens/booking_screen.dart';
import 'package:homeease/features/booking/screens/booking_detail_screen.dart';
import 'package:homeease/features/booking/screens/booking_history_screen.dart';
import 'package:homeease/features/tracking/screens/tracking_screen.dart';
import 'package:homeease/features/feedback/screens/feedback_screen.dart';
import 'package:homeease/features/notifications/screens/notifications_screen.dart';
import 'package:homeease/features/estimation/screens/estimation_screen.dart';
import 'package:homeease/features/service_provider/screens/service_provider_registration_screen.dart';
import 'package:homeease/features/service_provider/screens/service_provider_dashboard_screen.dart';

class AppRoutes {
  // Route names
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String phoneVerification = '/phone-verification';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String serviceList = '/service-list';
  static const String serviceDetail = '/service-detail';
  static const String booking = '/booking';
  static const String bookingDetail = '/booking-detail';
  static const String bookingHistory = '/booking-history';
  static const String tracking = '/tracking';
  static const String feedback = '/feedback';
  static const String notifications = '/notifications';
  static const String estimation = '/estimation';
  static const String serviceProviderRegistration = '/service-provider-registration';
  static const String serviceProviderDashboard = '/service-provider-dashboard';

  // Generate routes
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
          settings: settings,
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );

      case phoneVerification:
        return MaterialPageRoute(
          builder: (_) => PhoneVerificationScreen(
            phoneNumber: args is String ? args : '',
          ),
          settings: settings,
        );

      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );

      case editProfile:
        return MaterialPageRoute(
          builder: (_) => const EditProfileScreen(),
          settings: settings,
        );

      case serviceList:
        return MaterialPageRoute(
          builder: (_) => ServiceListScreen(
            serviceType: args is String ? args : '',
          ),
          settings: settings,
        );

      case serviceDetail:
        return MaterialPageRoute(
          builder: (_) => ServiceDetailScreen(
            serviceProviderId: args is String ? args : '',
          ),
          settings: settings,
        );

      case booking:
        return MaterialPageRoute(
          builder: (_) => const BookingScreen(),
          settings: settings,
        );

      case bookingDetail:
        return MaterialPageRoute(
          builder: (_) => BookingDetailScreen(
            bookingId: args is String ? args : '',
          ),
          settings: settings,
        );

      case bookingHistory:
        return MaterialPageRoute(
          builder: (_) => const BookingHistoryScreen(),
          settings: settings,
        );

      case tracking:
        return MaterialPageRoute(
          builder: (_) => TrackingScreen(
            bookingId: args is String ? args : '',
          ),
          settings: settings,
        );

      case feedback:
        return MaterialPageRoute(
          builder: (_) => FeedbackScreen(
            bookingId: args is String ? args : '',
          ),
          settings: settings,
        );

      case notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      case estimation:
        return MaterialPageRoute(
          builder: (_) => EstimationScreen(
            serviceType: args is String ? args : '',
          ),
          settings: settings,
        );

      case serviceProviderRegistration:
        return MaterialPageRoute(
          builder: (_) => const ServiceProviderRegistrationScreen(),
          settings: settings,
        );

      case serviceProviderDashboard:
        return MaterialPageRoute(
          builder: (_) => const ServiceProviderDashboardScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route not found'),
            ),
          ),
          settings: settings,
        );
    }
  }

  // Navigation helper methods
  static Future<T?> push<T extends Object?>(BuildContext context, String routeName, {Object? arguments}) {
    return Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return Navigator.pushReplacementNamed(context, routeName, arguments: arguments, result: result);
  }

  static Future<T?> pushAndRemoveUntil<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
    bool Function(Route<dynamic>)? predicate,
  }) {
    return Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      predicate ?? (route) => false,
      arguments: arguments,
    );
  }

  static void pop<T extends Object?>(BuildContext context, [T? result]) {
    Navigator.pop(context, result);
  }

  static void popUntil(BuildContext context, String routeName) {
    Navigator.popUntil(context, ModalRoute.withName(routeName));
  }

  static void popToRoot(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // Route transitions
  static Route<dynamic> _createRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.ease;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // Custom route with transition
  static Route<dynamic> pushWithTransition<T extends Object?>(
    BuildContext context,
    Widget page, {
    Object? arguments,
  }) {
    return _createRoute(page, RouteSettings(arguments: arguments));
  }
}








