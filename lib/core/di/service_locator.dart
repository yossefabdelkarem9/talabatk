import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabatk/core/cache/local_cache_service.dart';
import 'package:talabatk/data/services/auth_service.dart';
import 'package:talabatk/data/services/firestore_service.dart';
import 'package:talabatk/data/services/notification_service.dart';
import 'package:talabatk/data/services/analytics_service.dart';
import 'package:talabatk/data/services/crashlytics_service.dart';
import 'package:talabatk/data/services/storage_service.dart';
import 'package:talabatk/data/repositories/auth_repository_impl.dart';
import 'package:talabatk/data/repositories/address_repository_impl.dart';
import 'package:talabatk/data/repositories/category_repository_impl.dart';
import 'package:talabatk/data/repositories/restaurant_repository_impl.dart';
import 'package:talabatk/data/repositories/menu_item_repository_impl.dart';
import 'package:talabatk/domain/repositories/auth_repository.dart';
import 'package:talabatk/domain/repositories/address_repository.dart';
import 'package:talabatk/domain/repositories/category_repository.dart';
import 'package:talabatk/domain/repositories/restaurant_repository.dart';
import 'package:talabatk/domain/repositories/menu_item_repository.dart';
import 'package:talabatk/domain/usecases/auth/verify_phone_number_usecase.dart';
import 'package:talabatk/domain/usecases/auth/verify_otp_usecase.dart';
import 'package:talabatk/domain/usecases/auth/sign_in_with_google_usecase.dart';
import 'package:talabatk/domain/usecases/auth/sign_out_usecase.dart';
import 'package:talabatk/domain/usecases/auth/get_current_user_usecase.dart';
import 'package:talabatk/domain/usecases/auth/update_profile_usecase.dart';
import 'package:talabatk/domain/usecases/address/add_address_usecase.dart';
import 'package:talabatk/domain/usecases/address/update_address_usecase.dart';
import 'package:talabatk/domain/usecases/address/delete_address_usecase.dart';
import 'package:talabatk/domain/usecases/address/get_addresses_usecase.dart';
import 'package:talabatk/domain/usecases/address/get_default_address_usecase.dart';
import 'package:talabatk/domain/usecases/address/watch_addresses_usecase.dart';
import 'package:talabatk/domain/usecases/address/set_default_address_usecase.dart';
import 'package:talabatk/domain/usecases/category/get_categories_usecase.dart';
import 'package:talabatk/domain/usecases/category/watch_categories_usecase.dart';
import 'package:talabatk/domain/usecases/restaurant/get_popular_restaurants_usecase.dart';
import 'package:talabatk/domain/usecases/restaurant/get_restaurant_by_id_usecase.dart';
import 'package:talabatk/domain/usecases/restaurant/search_restaurants_usecase.dart';
import 'package:talabatk/domain/usecases/restaurant/watch_restaurants_usecase.dart';
import 'package:talabatk/domain/usecases/menu/watch_menu_items_usecase.dart';
import 'package:talabatk/presentation/providers/address_provider.dart';
import 'package:talabatk/presentation/providers/auth_provider.dart';
import 'package:talabatk/presentation/providers/category_provider.dart';
import 'package:talabatk/presentation/providers/restaurant_provider.dart';
import 'package:talabatk/presentation/providers/menu_provider.dart';

/// Global service locator instance.
///
/// Access registered services anywhere via `sl<T>()`.
/// Example: `sl<AuthService>()`, `sl<AuthProvider>()`
final GetIt sl = GetIt.instance;

/// Wire up the entire dependency graph.
///
/// Registration order matters:
///   1. External services (Firebase wrappers) — lazy singletons
///   2. Repositories — lazy singletons (depend on services)
///   3. Use cases — factories (lightweight, stateless, depend on repositories)
///   4. Providers — lazy singletons (depend on use cases)
///
/// Call once in [main] after [FirebaseService.initialize()].
Future<void> setupServiceLocator() async {
  // ─── Firebase Services (Lazy Singletons) ─────────────────────────
  sl.registerLazySingleton<AuthService>(
    () => AuthService(),
  );

  sl.registerLazySingleton<FirestoreService>(
    () => FirestoreService(),
  );

  sl.registerLazySingleton<StorageService>(
    () => StorageService(),
  );

  sl.registerLazySingleton<NotificationService>(
    () => NotificationService(),
  );

  sl.registerLazySingleton<AnalyticsService>(
    () => AnalyticsService(),
  );

  sl.registerLazySingleton<CrashlyticsService>(
    () => CrashlyticsService(),
  );

  // ─── Repositories (Lazy Singletons) ──────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      authService: sl<AuthService>(),
      firestoreService: sl<FirestoreService>(),
    ),
  );

  sl.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(
      firestoreService: sl<FirestoreService>(),
    ),
  );

  // ─── Auth Use Cases (Factories) ───────────────────────────────────
  sl.registerFactory<VerifyPhoneNumberUseCase>(
    () => VerifyPhoneNumberUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<VerifyOtpUseCase>(
    () => VerifyOtpUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<SignInWithGoogleUseCase>(
    () => SignInWithGoogleUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<SignOutUseCase>(
    () => SignOutUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<GetCurrentUserUseCase>(
    () => GetCurrentUserUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<RestoreSessionUseCase>(
    () => RestoreSessionUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<StreamAuthStateUseCase>(
    () => StreamAuthStateUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(sl<AuthRepository>()),
  );

  // ─── Address Use Cases (Factories) ────────────────────────────────
  sl.registerFactory<AddAddressUseCase>(
    () => AddAddressUseCase(sl<AddressRepository>()),
  );

  sl.registerFactory<UpdateAddressUseCase>(
    () => UpdateAddressUseCase(sl<AddressRepository>()),
  );

  sl.registerFactory<DeleteAddressUseCase>(
    () => DeleteAddressUseCase(sl<AddressRepository>()),
  );

  sl.registerFactory<GetAddressesUseCase>(
    () => GetAddressesUseCase(sl<AddressRepository>()),
  );

  sl.registerFactory<GetDefaultAddressUseCase>(
    () => GetDefaultAddressUseCase(sl<AddressRepository>()),
  );

  sl.registerFactory<WatchAddressesUseCase>(
    () => WatchAddressesUseCase(sl<AddressRepository>()),
  );

  sl.registerFactory<SetDefaultAddressUseCase>(
    () => SetDefaultAddressUseCase(sl<AddressRepository>()),
  );

  // ─── Providers (Lazy Singletons) ──────────────────────────────────
  sl.registerLazySingleton<AuthProvider>(
    () => AuthProvider(
      verifyPhoneNumber: sl<VerifyPhoneNumberUseCase>(),
      verifyOtp: sl<VerifyOtpUseCase>(),
      signInWithGoogle: sl<SignInWithGoogleUseCase>(),
      signOut: sl<SignOutUseCase>(),
      getCurrentUser: sl<GetCurrentUserUseCase>(),
      restoreSession: sl<RestoreSessionUseCase>(),
      streamAuthState: sl<StreamAuthStateUseCase>(),
      updateProfile: sl<UpdateProfileUseCase>(),
    ),
  );

  sl.registerLazySingleton<AddressProvider>(
    () => AddressProvider(
      getAddresses: sl<GetAddressesUseCase>(),
      getDefaultAddress: sl<GetDefaultAddressUseCase>(),
      addAddress: sl<AddAddressUseCase>(),
      updateAddress: sl<UpdateAddressUseCase>(),
      deleteAddress: sl<DeleteAddressUseCase>(),
      setDefaultAddress: sl<SetDefaultAddressUseCase>(),
      watchAddresses: sl<WatchAddressesUseCase>(),
    ),
  );

  // ─── Module 8 — Local Cache ───────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<LocalCacheService>(
    () => LocalCacheService(prefs),
  );

  // ─── Module 8 — Repositories ──────────────────────────────────────
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      firestoreService: sl<FirestoreService>(),
      cache: sl<LocalCacheService>(),
    ),
  );

  sl.registerLazySingleton<RestaurantRepository>(
    () => RestaurantRepositoryImpl(
      firestoreService: sl<FirestoreService>(),
      cache: sl<LocalCacheService>(),
    ),
  );

  sl.registerLazySingleton<MenuItemRepository>(
    () => MenuItemRepositoryImpl(
      firestoreService: sl<FirestoreService>(),
    ),
  );

  // ─── Module 8 — Use Cases ─────────────────────────────────────────
  sl.registerFactory<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(sl<CategoryRepository>()),
  );

  sl.registerFactory<WatchCategoriesUseCase>(
    () => WatchCategoriesUseCase(sl<CategoryRepository>()),
  );

  sl.registerFactory<GetPopularRestaurantsUseCase>(
    () => GetPopularRestaurantsUseCase(sl<RestaurantRepository>()),
  );

  sl.registerFactory<GetRestaurantByIdUseCase>(
    () => GetRestaurantByIdUseCase(sl<RestaurantRepository>()),
  );

  sl.registerFactory<SearchRestaurantsUseCase>(
    () => SearchRestaurantsUseCase(sl<RestaurantRepository>()),
  );

  sl.registerFactory<WatchRestaurantsUseCase>(
    () => WatchRestaurantsUseCase(sl<RestaurantRepository>()),
  );

  sl.registerFactory<WatchMenuItemsUseCase>(
    () => WatchMenuItemsUseCase(sl<MenuItemRepository>()),
  );

  // ─── Module 8 — Providers ─────────────────────────────────────────
  sl.registerLazySingleton<CategoryProvider>(
    () => CategoryProvider(
      getCategories: sl<GetCategoriesUseCase>(),
      watchCategories: sl<WatchCategoriesUseCase>(),
    ),
  );

  sl.registerLazySingleton<RestaurantProvider>(
    () => RestaurantProvider(
      getPopularRestaurants: sl<GetPopularRestaurantsUseCase>(),
      getRestaurantById: sl<GetRestaurantByIdUseCase>(),
      searchRestaurants: sl<SearchRestaurantsUseCase>(),
      watchRestaurants: sl<WatchRestaurantsUseCase>(),
    ),
  );

  sl.registerLazySingleton<MenuProvider>(
    () => MenuProvider(
      watchMenuItems: sl<WatchMenuItemsUseCase>(),
    ),
  );
}


/// Initialize [NotificationService] after the user has signed in.
/// Called separately from [setupServiceLocator] because it requires
/// a signed-in user to save the FCM token to Firestore.
Future<void> initNotificationsForUser(String userId) async {
  final notifService = sl<NotificationService>();
  await notifService.initialize();
  await notifService.saveTokenToFirestore(userId);
}
