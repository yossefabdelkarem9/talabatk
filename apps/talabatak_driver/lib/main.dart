import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/services/local_notification_service.dart';

import 'presentation/providers/driver_auth_provider.dart';
import 'presentation/screens/auth/driver_login_screen.dart';
import 'presentation/screens/auth/driver_register_screen.dart';
import 'presentation/screens/home/driver_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalNotificationService.initialize();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DriverAuthProvider()),
      ],
      child: const DriverApp(),
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final auth = context.read<DriverAuthProvider>();
    final isLoggedIn = auth.user != null;
    final isGoingToAuth = state.matchedLocation == '/login' || state.matchedLocation == '/register';

    if (!isLoggedIn && !isGoingToAuth) return '/login';
    if (isLoggedIn && isGoingToAuth) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DriverHomeScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const DriverLoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const DriverRegisterScreen(),
    ),
  ],
);

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Talabatak Driver',
      theme: ThemeData(primarySwatch: Colors.orange),
      routerConfig: _router,
    );
  }
}
