import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'rolled.dart';

/// A number that rolls to its new value, as a balance, a score or the items in
/// a basket. Each digit that changes turns, upward for more and downward for
/// less. A screen reader reads only the new value. With Reduce Motion it
/// changes at once.
///
/// ```dart
/// const StreamlineCounter(value: 1204)
/// ```
class StreamlineCounter extends StatelessWidget {
  /// A counter with [value].
  const StreamlineCounter({
    super.key,
    required this.value,
    this.format,
    this.textStyle,
    this.stagger = Duration.zero,
    this.style,
  });

  /// The number.
  final num value;

  /// Writes the number, as with separators and a unit; null writes it as Dart
  /// does.
  final String Function(num value)? format;

  /// The style of the digits, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// How much later each digit that changes starts than the one before it. With
  /// zero they change together.
  final Duration stagger;

  /// Its style, over [StreamlineThemeData.counterStyle]. Uses only `motion`.
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    return RawCounter(
      value: value,
      format: format,
      style: textStyle,
      stagger: stagger,
      motion:
          style?.motion ??
          theme.counterStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      transitionBuilder: (context, details, isUp, child) => Rolled(
        presence: details.presence,
        way: Rolling.drum,
        from: isUp == details.isLeaving ? -1 : 1,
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
        DiagnosticsProperty<Duration>(
          'stagger',
          stagger,
          defaultValue: Duration.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
