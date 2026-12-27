// A field that settles as the focus leaves it (a date's year typed in part, a
// number, a combobox's words): not while the reader looks at another window.
import 'dart:async';

import 'package:flutter/widgets.dart';

/// Tells a field that the focus has left it for good.
///
/// On a computer and in a browser Flutter takes the focus away while the app's
/// window is not the active one and gives it back to the same node after: what
/// is typed stays as it is, as in Flutter's own text field.
class RawFocusLeaving {
  /// Calls [left] once the focus is gone, and [hasFocus] says it has not come
  /// back.
  RawFocusLeaving({required this.hasFocus, required this.left});

  /// Whether the field has the focus.
  final bool Function() hasFocus;

  /// The field settles.
  final VoidCallback left;

  AppLifecycleListener? _away;

  /// The field lost the focus.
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

  /// Stops waiting for the window.
  void dispose() {
    _away?.dispose();
    _away = null;
  }
}
