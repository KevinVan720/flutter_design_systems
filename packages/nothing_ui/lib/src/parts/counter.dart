import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// A number whose digits move when it changes, such as a balance or a score.
///
/// ```dart
/// const NothingCounter(value: 1204)
/// ```
///
/// {@category Display}
class NothingCounter extends StatelessWidget {
  /// A counter with the number [value].
  const NothingCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, for example with a currency; null writes it as Dart
  /// does.
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [NothingThemeData.counterStyle]. Uses only
  /// [RawStyle.motion].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final digits = DefaultTextStyle.of(context).style.merge(textStyle);
    // Less than half a line, so that a digit never reaches the next one.
    final way =
        MediaQuery.textScalerOf(context).scale(digits.fontSize ?? 14) * 0.45;
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      motion:
          style?.motion ??
          NothingTheme.of(context).counterStyle?.motion ??
          nothingChangeMotion,
      transitionBuilder: (context, details, isUp, child) => NothingRise(
        presence: details.presence,
        rise: details.isLeaving == isUp ? -way : way,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<num>('value', value))
      ..add(
        ObjectFlagProperty<String Function(num value)?>.has('format', format),
      )
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
