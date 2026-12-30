import 'package:flutter/widgets.dart';

/// Tells a text field whether the list it opens is open, for a screen reader.
class ComicListOpen extends InheritedWidget {
  /// The state for the field in [child].
  const ComicListOpen({super.key, required this.open, required super.child});

  /// Whether the list is open.
  final bool open;

  /// The state above [context]; null when there is no list.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicListOpen>()?.open;

  @override
  bool updateShouldNotify(ComicListOpen oldWidget) => oldWidget.open != open;
}
