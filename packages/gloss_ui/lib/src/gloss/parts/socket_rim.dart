import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The border of an empty checkbox, radio button or step; fainter when
/// disabled.
Color glossSocketBorderColor(GlossColors c, {bool disabled = false}) {
  final light = c.brightness == Brightness.light;
  if (disabled) {
    return light ? const Color(0x1A000000) : const Color(0x1AFFFFFF);
  }
  return light ? const Color(0x33000000) : const Color(0x33FFFFFF);
}
