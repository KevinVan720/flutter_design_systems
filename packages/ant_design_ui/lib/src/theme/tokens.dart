import 'package:flutter/foundation.dart';

import 'colors.dart';
import 'metrics.dart';
import 'shape.dart';
import 'text_theme.dart';

/// The colours, text styles, sizes and corners for a desktop or for a phone.
///
/// {@category Theme}
@immutable
class AntTokens with Diagnosticable {
  /// Tokens with every value given.
  const AntTokens({
    required this.colors,
    required this.textTheme,
    required this.metrics,
    required this.corners,
  });

  /// The colours.
  final AntColors colors;

  /// The text styles.
  final AntTextTheme textTheme;

  /// The heights and spaces.
  final AntMetrics metrics;

  /// The corners of the theme.
  final AntCorners corners;

  /// A copy with the values given changed.
  AntTokens copyWith({
    AntColors? colors,
    AntTextTheme? textTheme,
    AntMetrics? metrics,
    AntCorners? corners,
  }) => AntTokens(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? this.textTheme,
    metrics: metrics ?? this.metrics,
    corners: corners ?? this.corners,
  );

  /// Between [a] and [b]. The sizes change halfway.
  static AntTokens lerp(AntTokens a, AntTokens b, double t) =>
      identical(a, b) || a == b
      ? a
      : AntTokens(
          colors: AntColors.lerp(a.colors, b.colors, t),
          textTheme: AntTextTheme.lerp(a.textTheme, b.textTheme, t),
          metrics: t < 0.5 ? a.metrics : b.metrics,
          corners: AntCorners.lerp(a.corners, b.corners, t),
        );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntTokens &&
          other.colors == colors &&
          other.textTheme == textTheme &&
          other.metrics == metrics &&
          other.corners == corners;

  @override
  int get hashCode => Object.hash(colors, textTheme, metrics, corners);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AntColors>('colors', colors))
      ..add(DiagnosticsProperty<AntTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<AntMetrics>('metrics', metrics))
      ..add(DiagnosticsProperty<AntCorners>('corners', corners));
  }
}
