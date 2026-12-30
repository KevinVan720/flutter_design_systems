import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/timed.dart';
import '../theme.dart';

/// A number that rolls to its new value, such as a total or a streak. It gets
/// smaller when there isn't enough room.
///
/// ```dart
/// MinimalCounter(streak, textStyle: t.giant, format: (v) => '${v}d')
/// ```
class MinimalCounter extends StatelessWidget {
  /// A counter that shows [value].
  const MinimalCounter(
    this.value, {
    super.key,
    this.textStyle,
    this.format,
    this.style,
  });

  /// The number.
  final int value;

  /// The text style; when null, the style's over [MinimalThemeData.figure].
  final TextStyle? textStyle;

  /// Its style, over [MinimalComponentThemes.counter].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `motion`.
  final MinimalStyle? style;

  /// Makes the text for the number, such as `12d`; null shows only the number.
  final String Function(int)? format;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.counter], const {});
    final layered = so.textStyle;
    final own =
        textStyle ?? (layered == null ? t.figure : t.figure.merge(layered));
    final ink = so.foregroundColor;
    final format = this.format;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: RawCounter(
        value: value,
        format: format == null ? null : (value) => format(value as int),
        style: ink == null ? own : own.c(ink),
        motion: RawMotionPolicy.of(context).reduceMotion
            ? RawMotion.none
            : so.motion ?? minimalTimed(t, t.motion.base),
        // The old character out of its slot, the new one in behind it: from
        // below as the value grows, from above as it falls.
        transitionBuilder: (context, details, isUp, child) {
          final from = isUp == details.isLeaving ? -1.0 : 1.0;
          return ClipRect(
            child: AnimatedBuilder(
              animation: details.presence,
              child: child,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(0, from * (1 - details.presence.value)),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(ObjectFlagProperty<String Function(int)>.has('format', format));
  }
}
