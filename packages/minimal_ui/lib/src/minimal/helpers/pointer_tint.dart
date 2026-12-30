/// How strong the highlight under the pointer is.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The opacity of the highlight under the pointer, for a control with the
/// background [fill]; null for one without.
double minimalHoverShare(MinimalThemeData t, Color? fill) {
  final neutral =
      fill == null ||
      fill.a == 0 ||
      fill == t.background ||
      fill == t.card ||
      fill == t.muted ||
      fill == t.sunken;
  if (!neutral) return 0.1;
  return t.isLightAppearance ? 0.045 : 0.12;
}

/// Leaves out the highlight under the pointer for the controls in [child], as
/// for a checkbox or a switch.
class MinimalStillUnderPointer extends InheritedWidget {
  /// [child] without a highlight under the pointer.
  const MinimalStillUnderPointer({super.key, required super.child});

  /// Whether [context] is inside one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalStillUnderPointer>() !=
      null;

  @override
  bool updateShouldNotify(MinimalStillUnderPointer oldWidget) => false;
}
