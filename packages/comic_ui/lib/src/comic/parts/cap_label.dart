// A control's one-line label drawn with its capitals on its box's middle (ui_core's RawCapCenter), at the cap height
// of the face it is set in. Every face wraps its label once, here, never its icon or its row; page code never does.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// Puts the capital letters of [child] in the middle of its box, for a label or
/// a text field with one line.
class ComicCapLabel extends StatelessWidget {
  /// Creates a [ComicCapLabel].
  const ComicCapLabel({super.key, this.display, required this.child});

  /// Whether the label has the typeface for titles; when null, the style of a
  /// [Text] says it.
  final bool? display;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final face = ComicTheme.of(context).type.typeface;
    final family = switch (child) {
      final Text text => text.style?.fontFamily,
      _ => null,
    };
    final lettered = display ?? (family != null && face.display.names(family));
    return RawCapCenter(
      capHeightFactor: lettered ? face.display.capHeight : face.text.capHeight,
      child: child,
    );
  }
}
