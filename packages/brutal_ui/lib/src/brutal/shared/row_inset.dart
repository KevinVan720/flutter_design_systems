import 'package:flutter/widgets.dart';

/// The space at the sides of a row that a [BrutalListGroup] covers with its
/// border; 0 outside a group.
class BrutalRowInset extends InheritedWidget {
  /// This [inset] for the row in [child].
  const BrutalRowInset({super.key, required this.inset, required super.child});

  /// The space at each side.
  final double inset;

  /// The nearest one above [context]; 0 outside a group.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrutalRowInset>()?.inset ?? 0;

  @override
  bool updateShouldNotify(BrutalRowInset old) => inset != old.inset;
}

/// A [row] in a group with a border [inset] wide. One that [keepsTextClear]
/// goes below the border and keeps its text away from it; any other stays
/// inside.
Widget brutalToSides(Widget row, double inset, {required bool keepsTextClear}) {
  return keepsTextClear
      ? BrutalRowInset(inset: inset, child: row)
      : BrutalRowInset(
          inset: 0,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: row,
          ),
        );
}
