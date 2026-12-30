import 'package:flutter/widgets.dart';

/// Tells a row which corners it has in its group.
class NothingRowPlace extends InheritedWidget {
  /// [child] in a row with [corners].
  const NothingRowPlace({
    super.key,
    required this.corners,
    required super.child,
  });

  /// The corners.
  final BorderRadiusDirectional corners;

  /// The corners of the row at [context]; null outside of a group.
  static BorderRadiusDirectional? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingRowPlace>()?.corners;

  @override
  bool updateShouldNotify(NothingRowPlace old) => corners != old.corners;
}
