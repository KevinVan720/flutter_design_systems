import 'package:flutter/widgets.dart';

/// The corners of the piece a row fills in a group: round where the group
/// ends, small between two rows. Not exported.
class NothingRowPlace extends InheritedWidget {
  /// [child] in a piece with [corners].
  const NothingRowPlace({
    super.key,
    required this.corners,
    required super.child,
  });

  /// The corners.
  final BorderRadiusDirectional corners;

  /// Those round [context]; null outside a group.
  static BorderRadiusDirectional? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingRowPlace>()?.corners;

  @override
  bool updateShouldNotify(NothingRowPlace old) => corners != old.corners;
}
