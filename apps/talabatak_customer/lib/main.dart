import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/di/service_locator.dart';
import 'core/env/app_env.dart';
import 'core/logger/app_logger.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'core/theme/app_colors.dart';
import 'data/services/firebase_service.dart';
import 'presentation/providers/address_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/category_provider.dart';
import 'presentation/providers/restaurant_provider.dart';
import 'presentation/providers/menu_provider.dart';
import 'presentation/providers/profile_provider.dart';
import 'presentation/providers/cart_provider.dart';
import 'presentation/providers/order_provider.dart';
import 'presentation/widgets/common/offline_banner.dart';

/// App entry point.
///
/// ─── Initialization Order ────────────────────────────────────────────
/// 1. WidgetsBinding
/// 2. Environment + SystemUI
/// 3. Firebase (native SDK)
/// 4. Dependency Injection graph
/// 5. runApp  ← widget tree + GoRouter fully mounted
/// 6. SplashScreen.initState → addPostFrameCallback → authProvider.initialize()
///
/// [authProvider.initialize()] is intentionally NOT called here.
/// Calling it before [runApp] creates a race condition where
/// [notifyListeners()] fires before GoRouter registers its listener,
/// silently dropping the redirect and freezing the app on the Splash screen.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── 1. Environment ─────────────────────────────────────────────────
  AppEnv.initialize();
  AppLogger.info('Environment: ${AppEnv.environment.name}', tag: 'Main');

  // ── 2. System UI ──────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── 3. Firebase ───────────────────────────────────────────────────
  // ── 3. Firebase ───────────────────────────────────────────────────
  await FirebaseService.initialize();
  AppLogger.info('Firebase initialized.', tag: 'Main');

  // ⚠️ التعديل هنا: إضافة شرط (!kIsWeb) لمنع تشغيل Crashlytics على الويب
  if (AppEnv.enableCrashlytics && !kIsWeb) {
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
    AppLogger.info('Crashlytics handlers attached.', tag: 'Main');
  } else if (kIsWeb) {
    AppLogger.info('Crashlytics is disabled on Web.', tag: 'Main');
  }

  // ── 4. Dependency Injection ───────────────────────────────────────
  await setupServiceLocator();
  AppLogger.info('Service locator ready.', tag: 'Main');

  // ── 5. Resolve AuthProvider (NOT initialized yet) ─────────────────
  // AuthProvider.initialize() is deferred to SplashScreen.initState
  // so GoRouter is fully mounted before the first auth state emission.
  final authProvider = sl<AuthProvider>();

  // ── 6. Router (created before runApp so GoRouter is ready) ────────
  final appRouter = AppRouter(authProvider: authProvider);

  // ── 7. Mount widget tree ──────────────────────────────────────────
  runApp(TalabatkApp(
    authProvider: authProvider,
    appRouter: appRouter,
  ));
}

class TalabatkApp extends StatefulWidget {
  const TalabatkApp({
    super.key,
    required this.authProvider,
    required this.appRouter,
  });

  final AuthProvider authProvider;
  final AppRouter appRouter;

  @override
  State<TalabatkApp> createState() => _TalabatkAppState();
}

class _TalabatkAppState extends State<TalabatkApp> {
  @override
  void dispose() {
    widget.appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: widget.authProvider),
        ChangeNotifierProvider<AddressProvider>(
          create: (_) => sl<AddressProvider>(),
        ),
        ChangeNotifierProvider<CategoryProvider>(
          create: (_) => sl<CategoryProvider>(),
        ),
        ChangeNotifierProvider<RestaurantProvider>(
          create: (_) => sl<RestaurantProvider>(),
        ),
        ChangeNotifierProvider<MenuProvider>(
          create: (_) => sl<MenuProvider>(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => sl<ProfileProvider>(),
        ),
        ChangeNotifierProvider<CartProvider>(
          create: (_) => sl<CartProvider>()..loadCart(),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => sl<OrderProvider>(),
        ),
      ],
      child: _AppView(appRouter: widget.appRouter),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView({required this.appRouter});

  final AppRouter appRouter;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) => MaterialApp.router(
        // ── Identity ────────────────────────────────────────────────
        title: 'طلباتك',
        debugShowCheckedModeBanner: false,

        // ── Theme (Unified App: dark default + calm light via settings) ──
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeController.instance.mode,

        // ── Localization ────────────────────────────────────────────
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
        ],
        locale: const Locale('ar'),

        // ── Router ──────────────────────────────────────────────────
        routerConfig: appRouter.router,

        // ── Builder ─────────────────────────────────────────────────
        builder: (context, child) {
          return OfflineBanner(
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
