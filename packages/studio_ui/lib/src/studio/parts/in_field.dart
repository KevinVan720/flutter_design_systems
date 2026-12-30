import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Tells a button beside the text of a field how high it may be, so that it keeps clear of the edge. It can still be
/// pressed over the whole height of the field. Not exported.
class StudioInField extends InheritedWidget {
  /// Marks [child] as the content of a field with room for a button of [most].
  const StudioInField({
    super.key,
    required this.most,
    this.place = AlignmentDirectional.center,
    required super.child,
  });

  /// The largest height of a button.
  final double most;

  /// Where a button stands within the area that can be pressed. At the end of a field that is the end of this area.
  final AlignmentDirectional place;

  /// The [place] that the field around [context] gives its buttons; the middle without a field.
  static AlignmentDirectional placeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StudioInField>()?.place ??
      AlignmentDirectional.center;

  /// The height of a button that is [height] by itself, or less when the field round [context] has less room.
  static double heightOf(BuildContext context, double height) => math.min(
    height,
    context.dependOnInheritedWidgetOfExactType<StudioInField>()?.most ?? height,
  );

  /// The space after a button at the end of a field [field] high: the same as
  /// above and below it. [button] is its height by itself.
  static double endOf(double field, double button) =>
      (field - math.min(button, field - 8)) / 2;

  @override
  bool updateShouldNotify(StudioInField old) =>
      most != old.most || place != old.place;
}
