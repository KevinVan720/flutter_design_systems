import 'package:flutter/widgets.dart';

/// The padding at the ends of the buttons below it, for buttons that share a row.
class LedgerButtonEnds extends InheritedWidget {
  /// Gives the buttons in [child] a padding of [pad].
  const LedgerButtonEnds({required super.child, this.pad = 16, super.key});

  /// The padding at each end.
  final double pad;

  /// The padding at [context]; null where a button takes its own.
  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerButtonEnds>()?.pad;

  @override
  bool updateShouldNotify(LedgerButtonEnds oldWidget) => pad != oldWidget.pad;
}
