import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A number set anew when it changes, as a clerk re-colours a figure: engraved
/// in the serif, and only the pieces that changed are rewritten, each fading out
/// where it stands as its successor colours in over it, in [LedgerMotion.slow];
/// nothing rolls or slides. A unit's word is one piece. Places are counted from
/// the end, so the units stay put when a new leading digit is written in, and
/// every digit takes the width of the widest one so the figure never shivers.
/// It lands on exactly the value it was given and, with reduced motion on,
/// swaps. It stands as in a sentence of the reader's direction.
/// It reads as the figure printed ([format] renders it: `12 days`, `1,284`).
/// [style] defaults to the engraved medium figure.
///
/// ```dart
/// LedgerCounter(streak, format: (v) => '\$v days')
/// ```
class LedgerCounter extends StatelessWidget {
  /// A number at [value] that is redrawn when it changes.
  const LedgerCounter(this.value, {this.style, this.format, super.key});

  /// The number shown.
  final int value;

  /// The type it prints in; null is the theme's medium figure.
  final TextStyle? style;

  /// How the value is rendered; plain digits when omitted.
  final String Function(int value)? format;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('format', format));
    properties
      ..add(IntProperty('value', value))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final format = this.format;
    return RawCounter(
      tabular: true,
      value: value,
      format: format == null ? null : (value) => format(value.toInt()),
      style: (style ?? t.figureMedium).colored(style?.color ?? t.textPrimary),
      motion: t.motion.slow,
      transitionBuilder: (context, details, isUp, child) =>
          FadeTransition(opacity: details.presence, child: child),
    );
  }
}
