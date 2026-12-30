import 'dart:async';

import 'package:flutter/widgets.dart';

/// Tells a drag that the user ended from one whose finger the system took away,
/// such as for a call. Flutter ends both in the same way.
///
/// Put [listen] round the widget with the drag, and ask [isTaken] in the drag's
/// `onEnd`: a [Listener] hears of it before the drag does.
class TakenPointer {
  bool _isTaken = false;

  /// Whether the pointer is being taken away right now.
  bool get isTaken => _isTaken;

  /// For a [Listener.onPointerCancel].
  void onCancel(PointerCancelEvent event) {
    _isTaken = true;
    // The drag ends with the same event.
    scheduleMicrotask(() => _isTaken = false);
  }

  /// Listens round [child].
  Widget listen(Widget child) =>
      Listener(onPointerCancel: onCancel, child: child);
}
