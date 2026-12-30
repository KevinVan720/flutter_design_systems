import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Round what stands beside a field's words: a button in it is at most [most] high,
/// so that it stands clear of the field's edge. A finger reaches it from edge to
/// edge all the same. Not exported.
class KeycapInField extends InheritedWidget {
  /// Round [child], in a field with room for a button of [most].
  const KeycapInField({super.key, required this.most, required super.child});

  /// A button's greatest height.
  final double most;

  /// [height], a button's own, or what the field round [context] has room for.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<KeycapInField>()?.most ?? height,
  );

  /// The space after a button at the end of a field [field] high: the same as
  /// above and below it. [button] is its height by itself, [target] the width
  /// that can be pressed when that is more.
  static double endOf(double field, double button, {double target = 0}) {
    final face = math.min(button, field - 8);
    return math.max(0, (field - math.max(face, target)) / 2);
  }

  @override
  bool updateShouldNotify(KeycapInField old) => most != old.most;
}
