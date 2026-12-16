import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/services/local_notification_service.dart';

import 'presentation/providers/merchant_auth_provider.dart';
import 'presentation/screens/auth/merchant_login_screen.dart';
import 'presentation/screens/auth/merchant_register_screen.dart';
import 'presentation/screens/auth/merchant_onboarding_screen.dart';
import 'presentation/screens/home/merchant_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalNotificationService.initialize();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MerchantAuthProvider()),
      ],
      child: const MerchantApp(),
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final auth = context.read<MerchantAuthProvider>();
    final isLoggedIn = auth.user != null;
    final hasProfile = auth.merchantProfile != null;
    final isGoingToAuth = state.matchedLocation == '/login' || state.matchedLocation == '/register';

    if (!isLoggedIn && !isGoingToAuth) return '/login';
    if (isLoggedIn && !hasProfile && state.matchedLocation != '/onboarding') return '/onboarding';
    if (isLoggedIn && hasProfile && (isGoingToAuth || state.matchedLocation == '/onboarding')) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MerchantHomeScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const MerchantLoginScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const MerchantOnboardingScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const MerchantRegisterScreen(),
    ),
  ],
);

class MerchantApp extends StatelessWidget {
  const MerchantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Talabatak Merchant',
      theme: ThemeData(primarySwatch: Colors.green),
      routerConfig: _router,
    );
  }
}
