import 'package:flutter/widgets.dart';

/// That a row stands in a group, which has the ground and the lines, and the
/// corners it has there. Not exported.
class WeRowPlace extends InheritedWidget {
  /// [child] in a place with [corners].
  const WeRowPlace({
    super.key,
    required this.corners,
    this.apart = false,
    this.last = false,
    required super.child,
  });

  /// [child] in a row, where nothing is a row itself.
  const WeRowPlace.none({super.key, required super.child})
    : corners = null,
      apart = false,
      last = false;

  /// The corners.
  final BorderRadiusGeometry? corners;

  /// Whether the group leaves out its ground under a [WeRowNote].
  final bool apart;

  /// Whether nothing of the group comes after the row.
  final bool last;

  /// The place round [context]; null outside a group.
  static WeRowPlace? of(BuildContext context) {
    final place = context.dependOnInheritedWidgetOfExactType<WeRowPlace>();
    return place?.corners == null ? null : place;
  }

  /// The corners of the place round [context]; null outside a group.
  static BorderRadiusGeometry? maybeOf(BuildContext context) =>
      of(context)?.corners;

  @override
  bool updateShouldNotify(WeRowPlace old) =>
      corners != old.corners || apart != old.apart || last != old.last;
}

/// Of [block], the corners of a place that holds several rows, those of its
/// first and its last row; square where there is no such place. Not exported.
BorderRadius weRowCorners(
  BorderRadius? block, {
  required bool isFirst,
  required bool isLast,
}) => BorderRadius.only(
  topLeft: isFirst ? block?.topLeft ?? Radius.zero : Radius.zero,
  topRight: isFirst ? block?.topRight ?? Radius.zero : Radius.zero,
  bottomLeft: isLast ? block?.bottomLeft ?? Radius.zero : Radius.zero,
  bottomRight: isLast ? block?.bottomRight ?? Radius.zero : Radius.zero,
);
