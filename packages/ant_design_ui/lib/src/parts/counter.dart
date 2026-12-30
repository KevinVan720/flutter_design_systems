import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rise.dart';

/// A number whose digits roll when it changes.
///
/// ```dart
/// AntCounter(value: open, textStyle: type.heading3)
/// ```
///
/// {@category Display}
class AntCounter extends StatelessWidget {
  /// The number [value].
  const AntCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, such as with a unit; as the app's language does when
  /// null.
  final String Function(num value)? format;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [AntThemeData.counterStyle].
  ///
  /// Uses only `motion`.
  final AntStyle? style;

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
          AntTheme.of(context).counterStyle?.motion ??
          antChangeMotion,
      transitionBuilder: (context, details, isUp, child) => AntRise(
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
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
