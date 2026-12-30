import 'dart:async';

import 'package:flutter/scheduler.dart';

/// Moves the colours of everything that is running, fifteen times a second.
abstract final class NothingDrift {
  /// The time between two steps, in milliseconds.
  static const int step = 67;

  static final Set<void Function(double ms)> _pieces = {};
  static Timer? _timer;

  /// Calls [piece] at each step until it is removed.
  static void add(void Function(double ms) piece) {
    _pieces.add(piece);
    _timer ??= Timer.periodic(const Duration(milliseconds: step), _tick);
  }

  /// Stops calling [piece].
  static void remove(void Function(double ms) piece) {
    _pieces.remove(piece);
    if (_pieces.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }

  static void _tick(Timer timer) {
    // A hidden app draws nothing.
    if (!SchedulerBinding.instance.framesEnabled) return;
    for (final piece in _pieces.toList(growable: false)) {
      piece(step.toDouble());
    }
  }
}
