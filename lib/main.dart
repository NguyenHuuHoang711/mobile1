// import 'package:fellow4u/routes/app_router.dart';
// import 'package:fellow4u/features/staticScreen/providers/index.dart';
// import 'package:fellow4u/features/staticScreen/services/index.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   final prefs = await SharedPreferences.getInstance();
//   runApp(MyApp(prefs: prefs));
// }

// class MyApp extends StatelessWidget {
//   final SharedPreferences prefs;

//   const MyApp({super.key, required this.prefs});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         // Services
//         Provider(create: (_) => ApiClient(prefs)),
//         Provider(create: (context) => AuthService(context.read<ApiClient>())),
//         Provider(create: (context) => UserService(context.read<ApiClient>())),
//         Provider(create: (context) => GuideService(context.read<ApiClient>())),
//         Provider(create: (context) => TourService(context.read<ApiClient>())),
//         Provider(create: (context) => TripService(context.read<ApiClient>())),
//         Provider(create: (context) => NewsService(context.read<ApiClient>())),
//         Provider(
//           create: (context) => ConversationService(context.read<ApiClient>()),
//         ),
//         Provider(
//           create: (context) => NotificationService(context.read<ApiClient>()),
//         ),
//         Provider(create: (context) => SearchService(context.read<ApiClient>())),

//         // Providers (State Management)
//         ChangeNotifierProvider(
//           create: (context) => AuthProvider(
//             context.read<AuthService>(),
//             context.read<UserService>(),
//           ),
//         ),
//         ChangeNotifierProvider(
//           create: (context) => GuideProvider(context.read<GuideService>()),
//         ),
//         ChangeNotifierProvider(
//           create: (context) => TourProvider(context.read<TourService>()),
//         ),
//         ChangeNotifierProvider(
//           create: (context) => TripProvider(context.read<TripService>()),
//         ),
//         ChangeNotifierProvider(
//           create: (context) => NewsProvider(context.read<NewsService>()),
//         ),
//       ],
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'Fellow4U',
//         onGenerateRoute: AppRouter.generateRoute,
//         initialRoute: AppRouter.splash,
//       ),
//     );
//   }
// }
