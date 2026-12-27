import 'package:flutter/widgets.dart';

/// That a row stands in a group, which has the ground and the lines, and the
/// corners it has there. Not exported.
class WeRowPlace extends InheritedWidget {
  /// [child] in a place with [corners].
  const WeRowPlace({super.key, required this.corners, required super.child});

  /// [child] in a row, where nothing is a row itself.
  const WeRowPlace.none({super.key, required super.child}) : corners = null;

  /// The corners.
  final BorderRadiusGeometry? corners;

  /// Those round [context]; null outside a group.
  static BorderRadiusGeometry? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WeRowPlace>()?.corners;

  @override
  bool updateShouldNotify(WeRowPlace old) => corners != old.corners;
}
