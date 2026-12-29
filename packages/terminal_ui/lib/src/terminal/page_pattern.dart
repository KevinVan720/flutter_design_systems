/// Bars printed across the page, as on the paper of a line printer:
/// [TermPagePattern] (`TermPageGround` draws it).
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Bars printed on the page's ground, as on a line printer's paper: each [lines] lines of the grid high, [gap] lines
/// apart, in a [color] of its own. They are part of the page: they move with it as it scrolls, and what stands over
/// the page (a menu, a dialog, a filled row) covers them. None by default. `TermPageGround` draws them, and with it
/// [TermHost], [TermApp], [TermPageRoute] and [TermScaffold].
///
/// ```dart
/// final theme = TermThemeData.light().copyWith(
///   pagePattern: const TermPagePattern(color: Color(0xFFE6EFE0)),
/// );
/// ```
@immutable
class TermPagePattern with Diagnosticable {
  /// Bars of [color], [lines] lines high and [gap] lines apart.
  const TermPagePattern({required this.color, this.lines = 1, this.gap = 2})
    : assert(lines > 0, 'a bar is higher than nothing'),
      assert(gap >= 0, 'bars do not overlap');

  /// A plain page: Terminal's own.
  static const none = TermPagePattern(color: Color(0x00000000));

  /// The bars' colour, over the page's own ground. The page's words stand on it: pick one they read on.
  final Color color;

  /// How high a bar is, in lines of the grid.
  final double lines;

  /// The plain page between two bars, in lines of the grid; the page begins with it.
  final double gap;

  /// Whether nothing is drawn.
  bool get isNone => color.a == 0;

  /// A copy with the given fields replaced.
  TermPagePattern copyWith({Color? color, double? lines, double? gap}) =>
      TermPagePattern(
        color: color ?? this.color,
        lines: lines ?? this.lines,
        gap: gap ?? this.gap,
      );

  /// Between [a] and [b] at [t]: bars fade in and out in their place.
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
