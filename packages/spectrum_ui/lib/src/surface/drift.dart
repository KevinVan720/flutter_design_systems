import 'dart:async';

import 'package:flutter/scheduler.dart';

/// The clock running pieces drift by: fifteen steps a second, all of them in
/// one step, and none while no piece runs. Not exported.
///
/// The colours move so slowly that no step shows at this rate.
abstract final class SpectrumDrift {
  /// The time between two steps, in milliseconds.
  static const int step = 67;

  static final Set<void Function(double ms)> _pieces = {};
  static Timer? _timer;

  /// Steps [piece] until it is removed.
  static void add(void Function(double ms) piece) {
    _pieces.add(piece);
    _timer ??= Timer.periodic(const Duration(milliseconds: step), _tick);
  }

  /// Stops stepping [piece].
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
