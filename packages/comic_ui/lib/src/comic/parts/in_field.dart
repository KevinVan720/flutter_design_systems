import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Round what stands beside a field's words: a button in it is at most [most] high,
/// so that it stands clear of the field's edge. A finger reaches it from edge to
/// edge all the same. Not exported.
class ComicInField extends InheritedWidget {
  /// Round [child], in a field with room for a button of [most].
  const ComicInField({
    super.key,
    required this.most,
    this.atEnd = false,
    required super.child,
  });

  /// A button's greatest height.
  final double most;

  /// Whether a button is at the end of the area that can be pressed, not in its
  /// middle. The field then gives all the space after it.
  final bool atEnd;

  /// Whether the field around [context] asks for that; false without a field.
  static bool isAtEnd(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicInField>()?.atEnd ??
      false;

  /// [height], a button's own, or what the field round [context] has room for.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<ComicInField>()?.most ?? height,
  );

  /// Whether [context] is in a field, where a button's glyph and the room round it are smaller.
  static bool isRound(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicInField>() != null;

  @override
  bool updateShouldNotify(ComicInField old) =>
      most != old.most || atEnd != old.atEnd;
}
