/// Bars across the page.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Bars across the background of a page, as on printer paper; it is [TermThemeData.pagePattern].
///
/// They scroll with the page. There are none by default.
///
/// ```dart
/// final theme = TermThemeData.light().copyWith(
///   pagePattern: const TermPagePattern(color: Color(0xFFE6EFE0)),
/// );
/// ```
@immutable
class TermPagePattern with Diagnosticable {
  /// Bars of [color].
  const TermPagePattern({required this.color, this.lines = 1, this.gap = 2})
    : assert(lines > 0, 'a bar is higher than nothing'),
      assert(gap >= 0, 'bars do not overlap');

  /// No bars.
  static const none = TermPagePattern(color: Color(0x00000000));

  /// The colour of the bars. The page's text must still be easy to read on it.
  final Color color;

  /// The height of a bar, in lines of the grid.
  final double lines;

  /// The space between two bars, in lines of the grid.
  final double gap;

  /// Whether there are no bars.
  bool get isNone => color.a == 0;

  /// A copy with the given values replaced.
  TermPagePattern copyWith({Color? color, double? lines, double? gap}) =>
      TermPagePattern(
        color: color ?? this.color,
        lines: lines ?? this.lines,
        gap: gap ?? this.gap,
      );

  /// Between [a] and [b] at [t].
  static TermPagePattern lerp(TermPagePattern a, TermPagePattern b, double t) {
    if (a.isNone && b.isNone) return t < 0.5 ? a : b;
    if (a.isNone) {
      return b.copyWith(color: b.color.withValues(alpha: b.color.a * t));
    }
    if (b.isNone) {
      return a.copyWith(color: a.color.withValues(alpha: a.color.a * (1 - t)));
    }
    return TermPagePattern(
      color: Color.lerp(a.color, b.color, t)!,
      lines: ui.lerpDouble(a.lines, b.lines, t)!,
      gap: ui.lerpDouble(a.gap, b.gap, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TermPagePattern &&
      other.color == color &&
      other.lines == lines &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(color, lines, gap);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(DoubleProperty('lines', lines, defaultValue: 1))
      ..add(DoubleProperty('gap', gap, defaultValue: 2));
  }
}
