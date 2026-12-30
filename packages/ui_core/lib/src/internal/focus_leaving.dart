// A field that settles as the focus leaves it (a date's year typed in part, a
// number, a combobox's words): not while the reader looks at another window.
import 'dart:async';

import 'package:flutter/widgets.dart';

/// Tells a field that it lost the focus, but not when only the app's window
/// became inactive.
class RawFocusLeaving {
  /// Calls [left] when the focus is gone and [hasFocus] returns false.
  RawFocusLeaving({required this.hasFocus, required this.left});

  /// Whether the field has the focus.
  final bool Function() hasFocus;

  /// Called when the field has lost the focus.
  final VoidCallback left;

  AppLifecycleListener? _away;

  /// Call this when the focus node loses the focus.
  void lost() {
    final focus = FocusManager.instance;
    final state = WidgetsBinding.instance.lifecycleState;
    final suspended =
        state != null &&
        state != AppLifecycleState.resumed &&
        focus.primaryFocus == focus.rootScope;
    if (!suspended) return left();
    _away ??= AppLifecycleListener(
      onResume: () {
        dispose();
        // Flutter gives the focus back in a microtask queued before this one.
        scheduleMicrotask(() {
          if (!hasFocus()) left();
        });
      },
    );
  }

  /// Stops waiting.
  void dispose() {
    _away?.dispose();
    _away = null;
  }
}
