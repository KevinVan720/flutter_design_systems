import 'package:flutter/widgets.dart';

/// How many lines a button's label may have: two, or three with large text.
class Fluent2LabelRoom {
  /// The lines for a label in [type].
  factory Fluent2LabelRoom(BuildContext context, TextStyle type) {
    final scaler = MediaQuery.textScalerOf(context);
    return Fluent2LabelRoom._(
      scaler.scale(type.fontSize ?? 14) * (type.height ?? 1.25),
      scaler.scale(16) > 20 ? 3 : 2,
    );
  }

  const Fluent2LabelRoom._(this.line, this.lines);

  /// The height of one line.
  final double line;

  /// The most lines.
  final int lines;

  /// The space above and below one line in a button of [height], at most 6.
  double spare(double height) => ((height - line) / 2).clamp(0, 6);
}
