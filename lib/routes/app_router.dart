import 'package:flutter/material.dart';
import 'package:fellow4u/features/splash/splash.dart';
import 'package:fellow4u/features/onboarding/onboarding.dart';
import 'package:fellow4u/features/auth/sign_up.dart';
import 'package:fellow4u/features/auth/sign_in.dart';
import 'package:fellow4u/features/auth/forgot_password.dart';
import 'package:fellow4u/features/auth/check_email.dart';
// import 'package:fellow4u/features/home/my_trip.dart';
// import 'package:fellow4u/features/home/home.dart';

class AppRouter {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String signin = '/signin';
  static const String forgotPassword = '/forgot-password';
  static const String checkEmail = '/check-email';
  static const String myTrips = '/my-trips';

  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case onboarding:
        return MaterialPageRoute(builder: (_) => OnboardingScreen());

      // case home:
      //   return MaterialPageRoute(builder: (_) => const HomeScreen());

      case login:
      // return MaterialPageRoute(builder: (_) => const LoginScreen());

      case signin:
        return MaterialPageRoute(builder: (_) => const SignInScreen());

      case signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());

      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case checkEmail:
        return MaterialPageRoute(builder: (_) => const CheckEmailScreen());
      // case myTrips:
      // return MaterialPageRoute(builder: (_) => const MyTripsPage());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("No route found"))),
        );
    }
  }
}
