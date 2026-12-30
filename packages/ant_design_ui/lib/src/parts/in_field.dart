import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/metrics.dart';

/// Tells a button beside the text of a field that it is there: it is then
/// small, and at most [most] high.
class AntInField extends InheritedWidget {
  /// Round [child], in a field with room for a button of [most].
  const AntInField({super.key, required this.most, required super.child});

  /// The greatest height of a button.
  final double most;

  /// [size], a button's own, or small in a field round [context].
  static AntSize sizeOf(BuildContext context, AntSize size) =>
      _of(context) == null ? size : AntSize.small;

  /// [height], or less when the field around [context] has no space for it.
  static double heightOf(BuildContext context, double height) =>
      math.min(height, _of(context)?.most ?? height);

  static AntInField? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntInField>();

  @override
  bool updateShouldNotify(AntInField old) => most != old.most;
}
