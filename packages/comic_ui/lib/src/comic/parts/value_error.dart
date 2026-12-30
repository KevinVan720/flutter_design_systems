import 'package:flutter/widgets.dart';

/// Tells the button below it that its value is wrong, so that a screen reader
/// can say it.
class ComicValueError extends InheritedWidget {
  /// The value of the button in [child] is wrong while [error] is true.
  const ComicValueError({super.key, required this.error, required super.child});

  /// Whether the value is wrong.
  final bool error;

  /// Whether the value at [context] is wrong.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicValueError>()?.error ??
      false;

  @override
  bool updateShouldNotify(ComicValueError oldWidget) =>
      error != oldWidget.error;
}
