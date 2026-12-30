import 'package:flutter/widgets.dart';

import '../theme.dart';

/// [token], one of Fluent's light greys, as a transparent black in light mode,
/// so that it also shows on a grey page. In dark mode [token] itself.
Color fluent2SubtleStep(Fluent2ThemeData t, Color token) {
  if (t.brightness == Brightness.dark || token.a < 1) return token;
  // The least of the step's ink that, over white, gives the token.
  final step = [
    1 - token.r,
    1 - token.g,
    1 - token.b,
  ].reduce((a, b) => a > b ? a : b);
  if (step <= 0) return token;
  return Color.from(
    alpha: step,
    red: 1 - (1 - token.r) / step,
    green: 1 - (1 - token.g) / step,
    blue: 1 - (1 - token.b) / step,
  );
}
