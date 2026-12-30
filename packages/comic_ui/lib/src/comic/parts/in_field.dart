import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Limits the height of a button in a text field.
class ComicInField extends InheritedWidget {
  /// Limits the buttons in [child] to a height of [most].
  const ComicInField({
    super.key,
    required this.most,
    this.atEnd = false,
    required super.child,
  });

  /// The greatest height of a button.
  final double most;

  /// Whether a button is at the end of the area that can be pressed, not in its
  /// middle. The field then gives all the space after it.
  final bool atEnd;

  /// Whether the field around [context] asks for that; false without a field.
  static bool isAtEnd(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicInField>()?.atEnd ??
      false;

  /// The [height] of a button, or less when it is in a field.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<ComicInField>()?.most ?? height,
  );

  /// Whether [context] is in a text field.
  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicInField>() != null;

  @override
  bool updateShouldNotify(ComicInField old) =>
      most != old.most || atEnd != old.atEnd;
}
