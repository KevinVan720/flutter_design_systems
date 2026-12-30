import 'package:flutter/widgets.dart';

/// Tells a row that it is in a group, and the corners it has there.
class WeRowPlace extends InheritedWidget {
  /// Tells [child] that it is in a group.
  const WeRowPlace({
    super.key,
    required this.corners,
    this.apart = false,
    this.last = false,
    required super.child,
  });

  /// Tells [child] that it isn't in a group.
  const WeRowPlace.none({super.key, required super.child})
    : corners = null,
      apart = false,
      last = false;

  /// The corners of the row; null outside a group.
  final BorderRadiusGeometry? corners;

  /// Whether the group has no background behind a [WeRowNote].
  final bool apart;

  /// Whether it is the last row.
  final bool last;

  /// The one around [context]; null outside a group.
  static WeRowPlace? of(BuildContext context) {
    final place = context.dependOnInheritedWidgetOfExactType<WeRowPlace>();
    return place?.corners == null ? null : place;
  }

  /// The corners for a row at [context]; null outside a group.
  static BorderRadiusGeometry? maybeOf(BuildContext context) =>
      of(context)?.corners;

  @override
  bool updateShouldNotify(WeRowPlace old) =>
      corners != old.corners || apart != old.apart || last != old.last;
}

/// The corners of one of several rows in [block]: round only at the first and
/// the last.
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
