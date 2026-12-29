import 'package:flutter/widgets.dart';

/// The lines a button's words may take: two, as Fluent wraps a long label, and
/// three in the large text a reader asked for. Plumbing of the buttons.
class Fluent2LabelRoom {
  /// The room of words in [type].
  factory Fluent2LabelRoom(BuildContext context, TextStyle type) {
    final scaler = MediaQuery.textScalerOf(context);
    return Fluent2LabelRoom._(
      scaler.scale(type.fontSize ?? 14) * (type.height ?? 1.25),
      scaler.scale(16) > 20 ? 3 : 2,
    );
  }

  const Fluent2LabelRoom._(this.line, this.lines);

  /// One line's height.
  final double line;

  /// How many lines there may be.
  final int lines;

  /// What one line leaves over and under it in a button [height] tall, 6 at
  /// the most: the room more lines keep to the rim.
  double spare(double height) => ((height - line) / 2).clamp(0, 6);
}
