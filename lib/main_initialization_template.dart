import 'package:fellow4u/features/staticScreen/providers/index.dart';
import 'package:fellow4u/features/staticScreen/services/index.dart';
import 'package:fellow4u/features/staticScreen/screens/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final apiClient = ApiClient(prefs);

  final authService = AuthService(apiClient);
  final userService = UserService(apiClient);
  final guideService = GuideService(apiClient);
  final tourService = TourService(apiClient);
  final tripService = TripService(apiClient);
  final newsService = NewsService(apiClient);
  final notificationService = NotificationService(apiClient);

  final authProvider = await AuthProvider.create(authService, userService);

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<AuthService>.value(value: authService),
        Provider<UserService>.value(value: userService),
        Provider<GuideService>.value(value: guideService),
        Provider<TourService>.value(value: tourService),
        Provider<TripService>.value(value: tripService),
        Provider<NewsService>.value(value: newsService),
        Provider<NotificationService>.value(value: notificationService),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => GuideProvider(guideService)),
        ChangeNotifierProvider(create: (_) => TourProvider(tourService)),
        ChangeNotifierProvider(create: (_) => TripProvider(tripService)),
        ChangeNotifierProvider(create: (_) => NewsProvider(newsService)),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(notificationService),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fellow4U',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const SignInScreen(),
    );
  }
}
