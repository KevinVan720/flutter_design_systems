import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The greatest width of a field with its label and its help text.
const double retroDesktopFieldMeasure = 520;

/// Makes [field] at most [widest] wide, at the start of its space.
Widget retroDesktopMeasured(
  Widget field, {
  double widest = retroDesktopFieldMeasure,
}) => Align(
  alignment: AlignmentDirectional.topStart,
  widthFactor: 1,
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: BoxConstraints(maxWidth: widest),
    child: field,
  ),
);

/// Lets a component that has a text field in it name that field itself.
class RetroDesktopFieldHooks extends InheritedWidget {
  /// For the text field in [child].
  const RetroDesktopFieldHooks({
    super.key,
    this.decorate,
    this.failureLine,
    this.nameOnly = false,
    required super.child,
  });

  /// Gives the field its name and its help text for a screen reader.
  final Widget Function(Widget editable)? decorate;

  /// Builds the error text.
  final Widget Function(Widget failure)? failureLine;

  /// Whether the label is shown but [decorate] names the field for a screen reader.
  final bool nameOnly;

  /// The nearest one, or null.
  static RetroDesktopFieldHooks? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RetroDesktopFieldHooks>();

  @override
  bool updateShouldNotify(RetroDesktopFieldHooks oldWidget) =>
      decorate != oldWidget.decorate ||
      failureLine != oldWidget.failureLine ||
      nameOnly != oldWidget.nameOnly;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Widget Function(Widget)>.has('decorate', decorate),
      )
      ..add(
        ObjectFlagProperty<Widget Function(Widget)>.has(
          'failureLine',
          failureLine,
        ),
      )
      ..add(FlagProperty('nameOnly', value: nameOnly, ifTrue: 'name only'));
  }
}
