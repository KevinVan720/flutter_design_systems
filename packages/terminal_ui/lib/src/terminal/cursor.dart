/// The cursor.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The shape of the cursor.
enum TermCursorShape {
  /// A block over the character.
  block,

  /// A line before the character.
  bar,

  /// A line below the character.
  underline,

  /// A border around the character.
  outline,
}

/// The cursor in text fields and on the control with the keyboard's focus; it is [TermThemeData.cursor].
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(cursor: TermCursor.bar);
/// const steadyUnderline = TermCursor(shape: TermCursorShape.underline, steady: true);
/// ```
@immutable
class TermCursor with Diagnosticable {
  /// A cursor of your own.
  const TermCursor({
    this.shape = TermCursorShape.block,
    this.blink,
    this.steady = false,
    this.color,
  });

  /// A blinking block, which Terminal uses without another one.
  static const block = TermCursor();

  /// A blinking line before the character.
  static const bar = TermCursor(shape: TermCursorShape.bar);

  /// A blinking line below the character.
  static const underline = TermCursor(shape: TermCursorShape.underline);

  /// A blinking border around the character.
  static const outline = TermCursor(shape: TermCursorShape.outline);

  /// Its shape.
  final TermCursorShape shape;

  /// How long it is on, and then off, when it blinks; null takes about half a second.
  final Duration? blink;

  /// Whether it doesn't blink. It never does where the device asks for less motion.
  final bool steady;

  /// Its colour; null takes the accent colour.
  final Color? color;

  /// A copy with the given values replaced.
  TermCursor copyWith({
    TermCursorShape? shape,
    Duration? blink,
    bool? steady,
    Color? color,
  }) => TermCursor(
    shape: shape ?? this.shape,
    blink: blink ?? this.blink,
    steady: steady ?? this.steady,
    color: color ?? this.color,
  );

  @override
  bool operator ==(Object other) =>
      other is TermCursor &&
      other.shape == shape &&
      other.blink == blink &&
      other.steady == steady &&
      other.color == color;

  @override
  int get hashCode => Object.hash(shape, blink, steady, color);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<TermCursorShape>(
          'shape',
          shape,
          defaultValue: TermCursorShape.block,
        ),
      )
      ..add(DiagnosticsProperty<Duration>('blink', blink, defaultValue: null))
      ..add(FlagProperty('steady', value: steady, ifTrue: 'steady'))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// Paints a cursor of [shape] over [rect]; [width] is how thick its line is.
void termPaintCursorShape(
  Canvas canvas,
  Rect rect,
  TermCursorShape shape,
  Paint paint, {
  required double width,
  bool rtl = false,
}) {
  switch (shape) {
    case TermCursorShape.block:
      canvas.drawRect(rect, paint);
    case TermCursorShape.bar:
      canvas.drawRect(
        rtl
            ? Rect.fromLTRB(
                rect.right - width,
                rect.top,
                rect.right,
                rect.bottom,
              )
            : Rect.fromLTWH(rect.left, rect.top, width, rect.height),
        paint,
      );
    case TermCursorShape.underline:
      canvas.drawRect(
        Rect.fromLTRB(rect.left, rect.bottom - width, rect.right, rect.bottom),
        paint,
      );
    case TermCursorShape.outline:
      canvas.drawRect(
        rect.deflate(width / 2),
        Paint()
          ..color = paint.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
  }
}
