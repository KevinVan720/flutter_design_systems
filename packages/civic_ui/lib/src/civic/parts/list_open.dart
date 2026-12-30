import 'package:flutter/widgets.dart';

/// Tells a text field whether the list it opens is open, for a screen reader.
class CivicListOpen extends InheritedWidget {
  /// The state for the field in [child].
  const CivicListOpen({super.key, required this.open, required super.child});

  /// Whether the list is open.
  final bool open;

  /// The state above [context]; null when there is no list.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CivicListOpen>()?.open;

  @override
  bool updateShouldNotify(CivicListOpen oldWidget) => oldWidget.open != open;
}
