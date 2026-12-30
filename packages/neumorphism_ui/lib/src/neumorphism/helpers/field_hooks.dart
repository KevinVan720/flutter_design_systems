import 'package:flutter/widgets.dart';

/// Lets a component that has a text field in it name that field itself.
class NeumorphicFieldHooks extends InheritedWidget {
  /// For the text field in [child].
  const NeumorphicFieldHooks({
    super.key,
    this.decorate,
    this.failureLine,
    this.nameOnly = false,
    this.lines = true,
    this.expanded,
    required super.child,
  });

  /// Gives the field its name and its help text for a screen reader.
  final Widget Function(Widget editable)? decorate;

  /// Wraps the error text, which a screen reader then doesn't read by itself.
  final Widget Function(Widget failure)? failureLine;

  /// Whether the label is only the name for a screen reader, and doesn't show.
  final bool nameOnly;

  /// Whether the field shows its help and error text. Set it to false if they
  /// show somewhere else.
  final bool lines;

  /// Whether the list of the field is open; null for a field without one.
  final bool? expanded;

  /// The nearest one, or null.
  static NeumorphicFieldHooks? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NeumorphicFieldHooks>();

  @override
  bool updateShouldNotify(NeumorphicFieldHooks oldWidget) =>
      decorate != oldWidget.decorate ||
      failureLine != oldWidget.failureLine ||
      nameOnly != oldWidget.nameOnly ||
      lines != oldWidget.lines ||
      expanded != oldWidget.expanded;
}
