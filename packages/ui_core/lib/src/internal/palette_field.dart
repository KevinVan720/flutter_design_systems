/// Marks the field of a command palette, whose decorator has no words of its
/// own to say.
library;

import 'package:flutter/widgets.dart';

/// Round the palette's RawInputDecorator: a text field in it that makes a whole
/// node of its own keeps that node.
class PaletteField extends InheritedWidget {
  /// Marks the decorator in [child].
  const PaletteField({super.key, required super.child});

  /// Whether [context] stands in a palette's field.
  static bool isRound(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PaletteField>() != null;

  @override
  bool updateShouldNotify(PaletteField oldWidget) => false;
}
