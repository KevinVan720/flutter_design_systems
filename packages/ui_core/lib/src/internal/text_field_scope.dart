import 'package:flutter/widgets.dart';

/// Marks what the builder of a RawTextField draws, so that a tap on a label in
/// it places the cursor as a tap on the text does.
class TextFieldDecorationScope extends InheritedWidget {
  /// Marks [child].
  const TextFieldDecorationScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TextFieldDecorationScope>() != null;

  @override
  bool updateShouldNotify(TextFieldDecorationScope oldWidget) => false;
}
