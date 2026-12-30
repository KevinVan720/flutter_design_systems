import 'package:flutter/animation.dart';

/// Keeps the value of a spring between 0 and 1, for an opacity.
final Animatable<double> ledgerPresence = Animatable<double>.fromCallback(
  (v) => v.clamp(0.0, 1.0),
);
