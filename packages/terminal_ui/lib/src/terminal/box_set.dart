/// The lines that borders are drawn with.
library;

import 'package:flutter/foundation.dart';

/// The corners of a border.
enum TermCorners {
  /// Square, as in `┌ ┐ └ ┘`.
  square,

  /// Round, as in `╭ ╮ ╰ ╯`.
  rounded,
}

/// The kind of line of a border.
enum TermBoxLine {
  /// One line, as in `─`.
  single,

  /// Two lines, as in `═`.
  doubled,

  /// A dashed line, as in `┄`.
  dashed,
}

/// Characters for a border, in place of drawn lines.
@immutable
class TermBoxGlyphs with Diagnosticable {
  /// A border of [corner], [horizontal] and [vertical].
  const TermBoxGlyphs({
    required this.corner,
    required this.horizontal,
    required this.vertical,
  });

  /// The character at each corner.
  final String corner;

  /// The character of the top and the bottom.
  final String horizontal;

  /// The character of the sides.
  final String vertical;

  @override
  bool operator ==(Object other) =>
      other is TermBoxGlyphs &&
      other.corner == corner &&
      other.horizontal == horizontal &&
      other.vertical == vertical;

  @override
  int get hashCode => Object.hash(corner, horizontal, vertical);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('corner', corner))
      ..add(StringProperty('horizontal', horizontal))
      ..add(StringProperty('vertical', vertical));
  }
}

/// How all borders and lines are drawn: how thick, as which kind of line, with which corners, or as characters.
///
/// ```dart
/// final theme = TermThemeData.dark(box: TermBoxSet.rounded);
/// final heavyRounded = TermBoxSet.heavy.copyWith(corners: TermCorners.rounded);
/// ```
@immutable
class TermBoxSet with Diagnosticable {
  /// Lines of your own.
  const TermBoxSet({
    this.weight = 1,
    this.line = TermBoxLine.single,
    this.corners = TermCorners.square,
    this.glyphs,
  });

  /// Thin lines, which Terminal uses without another set.
  static const light = TermBoxSet();

  /// Thick lines.
  static const heavy = TermBoxSet(weight: 2);

  /// Double lines.
  static const doubled = TermBoxSet(line: TermBoxLine.doubled);

  /// Thin lines with round corners.
  static const rounded = TermBoxSet(corners: TermCorners.rounded);

  /// Dashed lines.
  static const dashed = TermBoxSet(line: TermBoxLine.dashed);

  /// The characters `+`, `-` and `|`.
  static const ascii = TermBoxSet(
    glyphs: TermBoxGlyphs(corner: '+', horizontal: '-', vertical: '|'),
  );

  /// How thick a line is at the normal text size.
  final double weight;

  /// The kind of line.
  final TermBoxLine line;

  /// The corners.
  final TermCorners corners;

  /// Characters in place of the lines; null draws lines.
  final TermBoxGlyphs? glyphs;

  /// Whether the corners are round.
  bool get isRounded => corners == TermCorners.rounded;

  /// A copy with the given values replaced.
  TermBoxSet copyWith({
    double? weight,
    TermBoxLine? line,
    TermCorners? corners,
    TermBoxGlyphs? glyphs,
  }) => TermBoxSet(
    weight: weight ?? this.weight,
    line: line ?? this.line,
    corners: corners ?? this.corners,
    glyphs: glyphs ?? this.glyphs,
  );

  @override
  bool operator ==(Object other) =>
      other is TermBoxSet &&
      other.weight == weight &&
      other.line == line &&
      other.corners == corners &&
      other.glyphs == glyphs;

  @override
  int get hashCode => Object.hash(weight, line, corners, glyphs);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('weight', weight, defaultValue: 1))
      ..add(
        EnumProperty<TermBoxLine>(
          'line',
          line,
          defaultValue: TermBoxLine.single,
        ),
      )
      ..add(
        EnumProperty<TermCorners>(
          'corners',
          corners,
          defaultValue: TermCorners.square,
        ),
      )
      ..add(
        DiagnosticsProperty<TermBoxGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: null,
        ),
      );
  }
}
