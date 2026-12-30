import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'windows.dart';

/// Marks the content beside the desktop navigation pane, which has its own
/// background colour.
class Fluent2Layer extends InheritedWidget {
  /// Marks [child] as that content.
  const Fluent2Layer({required super.child, super.key});

  /// The background of that content.
  static Color fillOf(Fluent2ThemeData t) => Color.alphaBlend(
    fluent2OnWindows(t)
        ? Fluent2WinColors.of(t).layerFillColorDefault
        : t.colors.neutralBackground1.withValues(alpha: 0.5),
    t.background,
  );

  /// Whether [context] is in that content.
  static bool around(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Fluent2Layer>() != null;

  /// The colour behind a page here: [fillOf] beside the navigation pane, the
  /// page colour elsewhere.
  static Color backgroundOf(BuildContext context) {
    final t = context.fluent2Theme;
    return around(context) ? fillOf(t) : t.background;
  }

  @override
  bool updateShouldNotify(Fluent2Layer oldWidget) => false;
}
