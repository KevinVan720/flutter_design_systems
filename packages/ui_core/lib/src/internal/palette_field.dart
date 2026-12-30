/// Marks the field of a command palette.
library;

import 'package:flutter/widgets.dart';

/// Marks the field of a command palette, so that its text field stays an
/// element of its own for a screen reader.
class PaletteField extends InheritedWidget {
  /// Marks [child].
  const PaletteField({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isRound(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PaletteField>() != null;

  @override
  bool updateShouldNotify(PaletteField oldWidget) => false;
}
