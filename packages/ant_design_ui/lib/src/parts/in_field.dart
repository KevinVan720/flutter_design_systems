import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/metrics.dart';

/// Tells a button beside the text of a field that it is there: it is then
/// small, and at most [most] high.
class AntInField extends InheritedWidget {
  /// Marks [child] as the content of a field with room for a button of [most].
  const AntInField({
    super.key,
    required this.most,
    this.atEnd = false,
    required super.child,
  });

  /// The greatest height of a button; infinite when the field takes the height
  /// that the button needs.
  final double most;

  /// Whether a button is at the end of the area that can be pressed, not in its
  /// middle.
  final bool atEnd;

  /// Whether the field around [context] asks for that; false without a field.
  static bool isAtEnd(BuildContext context) => _of(context)?.atEnd ?? false;

  /// The size of a button: small in a field around [context] that has
  /// only so much space, else its own [size].
  static AntSize sizeOf(BuildContext context, AntSize size) =>
      (_of(context)?.most ?? double.infinity).isFinite ? AntSize.small : size;

  /// [height], or less when the field around [context] has no space for it.
  static double heightOf(BuildContext context, double height) =>
      math.min(height, _of(context)?.most ?? height);

  static AntInField? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntInField>();

  /// The space after a button at the end of a field [field] high: the same as
  /// above and below it. [button] is its height by itself.
  static double endOf(double field, double button) =>
      (field - math.min(button, field - 8)) / 2;

  @override
  bool updateShouldNotify(AntInField old) =>
      most != old.most || atEnd != old.atEnd;
}
