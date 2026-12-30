import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/metrics.dart';

/// Round what stands beside a field's words: a button in it is a small one, and at most
/// [most] high, so that it stands clear of the field's edge. Not exported.
class AntInField extends InheritedWidget {
  /// Round [child], in a field with room for a button of [most].
  const AntInField({super.key, required this.most, required super.child});

  /// A button's greatest height.
  final double most;

  /// [size], a button's own, or small in a field round [context].
  static AntSize sizeOf(BuildContext context, AntSize size) =>
      _of(context) == null ? size : AntSize.small;

  /// [height], a button's own, or what the field round [context] has room for.
  static double heightOf(BuildContext context, double height) =>
      math.min(height, _of(context)?.most ?? height);

  static AntInField? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntInField>();

  @override
  bool updateShouldNotify(AntInField old) => most != old.most;
}
