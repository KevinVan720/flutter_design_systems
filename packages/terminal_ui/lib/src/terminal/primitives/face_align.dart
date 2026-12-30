import 'package:flutter/widgets.dart';

/// Where controls are in the size that can be pressed, for all below it.
class TermTapTargetAlign extends InheritedWidget {
  /// Sets [alignment] for all in [child].
  const TermTapTargetAlign({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where the controls are.
  final AlignmentGeometry alignment;

  /// The alignment at [context]; null if there is none.
  static AlignmentGeometry? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<TermTapTargetAlign>()
      ?.alignment;

  @override
  bool updateShouldNotify(TermTapTargetAlign oldWidget) =>
      oldWidget.alignment != alignment;
}
