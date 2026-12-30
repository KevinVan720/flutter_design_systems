import 'package:flutter/widgets.dart';

/// Draws a field's label, border and help text inside its text field, so that a
/// tap on them places the caret.
class LacquerTextFieldFrame extends InheritedWidget {
  /// [frame] around the text that has [focusNode], in [child].
  const LacquerTextFieldFrame({
    super.key,
    required this.focusNode,
    required this.frame,
    required super.child,
  });

  /// The focus node of the text.
  final FocusNode focusNode;

  /// Builds the field around the text.
  final Widget Function(Widget editable) frame;

  /// The frame for the text with [node], or null.
  static Widget Function(Widget editable)? of(
    BuildContext context,
    FocusNode? node,
  ) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<LacquerTextFieldFrame>();
    return scope != null && node != null && scope.focusNode == node
        ? scope.frame
        : null;
  }

  @override
  bool updateShouldNotify(LacquerTextFieldFrame oldWidget) =>
      frame != oldWidget.frame || focusNode != oldWidget.focusNode;
}
