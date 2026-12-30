import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A number whose digits change with an animation.
///
/// ```dart
/// LedgerCounter(streak, format: (v) => '\$v days')
/// ```
class LedgerCounter extends StatelessWidget {
  /// The number [value].
  const LedgerCounter(this.value, {this.style, this.format, super.key});

  /// The number.
  final int value;

  /// The text style; null takes [LedgerThemeData.figureMedium].
  final TextStyle? style;

  /// The number as text; null writes only its digits.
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
