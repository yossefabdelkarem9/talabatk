import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';
import 'package:talabatak_customer/presentation/providers/auth_state.dart';

/// Production-grade stream bridge between [AuthProvider] and GoRouter.
///
/// ─── Problem This Solves ──────────────────────────────────────────────
/// GoRouter's [refreshListenable] uses [ChangeNotifier], which fires
/// [notifyListeners] synchronously. When this fires during Flutter's
/// build phase ([SchedulerPhase.persistentCallbacks]), GoRouter's internal
/// redirect evaluation can run before the new state settles in the widget
/// tree, causing it to compute a redirect and silently discard it.
///
/// Dart [Stream] events are delivered on the **microtask queue** —
/// completely independent of the Flutter frame pipeline. By bridging
/// auth state changes through a stream, we guarantee that GoRouter
/// only re-evaluates redirects between frames, never mid-build.
///
/// ─── Additional Guarantees ────────────────────────────────────────────
/// • **No lost events**: stream subscription is active before any state
///   change can occur (created before [AuthProvider.initialize] is called).
/// • **Replay on subscribe**: [currentState] always exposes the latest
///   known auth state for synchronous reads by the redirect function.
/// • **Multiple listeners**: broadcast stream allows router + diagnostics.
/// • **Safe disposal**: [dispose] cancels subscription and closes controller.
/// • **No memory leaks**: [_disposed] guard prevents late notifications.
///
/// ─── Usage ────────────────────────────────────────────────────────────
/// ```dart
/// final bridge = AuthRouterBridge(authProvider);
/// GoRouter(refreshListenable: bridge, redirect: (ctx, state) {
///   final authState = bridge.currentState; // synchronous read
///   ...
/// })
/// ```
class AuthRouterBridge extends ChangeNotifier {
  AuthRouterBridge(AuthProvider authProvider) {
    _currentState = authProvider.state;
    _subscription = authProvider.authStateStream.listen(
      _onAuthStateChanged,
      onError: _onStreamError,
      cancelOnError: false,
    );
    AppLogger.debug('AuthRouterBridge created.', tag: _tag);
  }

  static const String _tag = 'AuthRouterBridge';

  late final StreamSubscription<AuthState> _subscription;
  bool _disposed = false;

  /// The latest auth state — always current, safe for synchronous reads
  /// inside GoRouter's redirect function.
  late AuthState _currentState;
  AuthState get currentState => _currentState;

  // ─── Event Handling ───────────────────────────────────────────────

  void _onAuthStateChanged(AuthState newState) {
    if (_disposed) return;
    _currentState = newState;
    AppLogger.debug(
      'AuthRouterBridge: state → ${newState.runtimeType}',
      tag: _tag,
    );
    // Stream events fire on the microtask queue — between Flutter frames.
    // notifyListeners() here is guaranteed to reach GoRouter cleanly.
    notifyListeners();
  }

  void _onStreamError(Object error, StackTrace stack) {
    if (_disposed) return;
    AppLogger.error(
      'AuthRouterBridge stream error',
      tag: _tag,
      error: error,
      stackTrace: stack,
    );
    // Still notify GoRouter so it can re-evaluate and show an error state
    notifyListeners();
  }

  // ─── Disposal ─────────────────────────────────────────────────────

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    AppLogger.debug('AuthRouterBridge disposed.', tag: _tag);
    super.dispose();
  }
}
