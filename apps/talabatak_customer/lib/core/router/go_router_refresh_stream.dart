import 'dart:async';
import 'package:flutter/foundation.dart';

/// Stream-based refresh trigger for GoRouter.
///
/// Converts any [Stream] into a [ChangeNotifier] that GoRouter
/// uses as its [refreshListenable]. Every event on the stream
/// triggers [notifyListeners], causing GoRouter to re-evaluate
/// its redirect function.
///
/// ─── Why Stream-based instead of ChangeNotifier forwarding? ──────────
/// A [ChangeNotifier] forwarded via [addListener] can silently drop
/// notifications when [notifyListeners] fires during a frame build
/// (inside [SchedulerPhase.persistentCallbacks]). Dart's async streams
/// are dispatched on the microtask queue — independent of the Flutter
/// frame pipeline — guaranteeing zero dropped events.
///
/// ─── Usage ────────────────────────────────────────────────────────────
/// ```dart
/// GoRouter(
///   refreshListenable: GoRouterRefreshStream(authProvider.authStateStream),
///   redirect: (context, state) { ... },
/// )
/// ```
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    // Subscribe to the stream and notify GoRouter on every event.
    _subscription = stream.listen(
      (_) => notifyListeners(),
      onError: (_) => notifyListeners(), // Also refresh on errors
      cancelOnError: false,
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
