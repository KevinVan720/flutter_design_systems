/// The label of the field around a control, so that a screen reader reads it
/// only once.
library;

import 'package:flutter/widgets.dart';

/// Tells a control the label of the field around it.
class ComicFieldLabel extends InheritedWidget {
  /// Creates a [ComicFieldLabel].
  const ComicFieldLabel({
    super.key,
    required this.label,
    required this.merged,
    required super.child,
  });

  /// The label of the field.
  final String label;

  /// Whether the control is read together with the field.
  final bool merged;

  /// [name], or null when a screen reader already reads it from the field
  /// around [context].
  static String? unsaid(
    BuildContext context,
    String? name, {
    bool group = false,
  }) {
    if (name == null) return null;
    final field = context.dependOnInheritedWidgetOfExactType<ComicFieldLabel>();
    if (field == null || !(field.merged || group)) return name;
    return name.trim().toLowerCase() == field.label.trim().toLowerCase()
        ? null
        : name;
  }

  @override
  bool updateShouldNotify(ComicFieldLabel oldWidget) =>
      oldWidget.label != label || oldWidget.merged != merged;
}
