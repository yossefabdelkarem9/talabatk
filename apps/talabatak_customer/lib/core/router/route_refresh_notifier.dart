import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:talabatak_customer/presentation/providers/auth_provider.dart';

/// Safely bridges [AuthProvider] state changes to GoRouter's
/// [refreshListenable], eliminating the race condition between
/// [ChangeNotifier.notifyListeners] and GoRouter's redirect evaluation.
///
/// ─── The Problem ──────────────────────────────────────────────────────
/// Flutter's frame pipeline has distinct phases. If [notifyListeners] fires
/// during [SchedulerPhase.persistentCallbacks] (i.e., while the widget tree
/// is being built), GoRouter may evaluate the redirect *before* the new
/// state is fully committed to the tree, then discard the result.
///
/// ─── The Solution ─────────────────────────────────────────────────────
/// Every [AuthProvider] notification is intercepted here. If the scheduler
/// is mid-frame, the notification is deferred via [addPostFrameCallback]
/// so GoRouter only re-evaluates the redirect once the frame is settled.
///
/// ─── Lifecycle ────────────────────────────────────────────────────────
/// Created in [AppRouter] constructor → disposed via [AppRouter.dispose].
class RouteRefreshNotifier extends ChangeNotifier {
  RouteRefreshNotifier(this._authProvider) {
    _authProvider.addListener(_onAuthChanged);
  }

  final AuthProvider _authProvider;
  bool _disposed = false;

  void _onAuthChanged() {
    if (_disposed) return;

    // SchedulerPhase.idle means Flutter is between frames — safe to notify.
    // Any other phase (persistentCallbacks, postFrameCallbacks, etc.)
    // means a build/layout/paint pass is in progress. Defer to next frame
    // to guarantee GoRouter evaluates the redirect on a clean slate.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      notifyListeners();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }
}
