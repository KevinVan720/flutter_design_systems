import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// A small picture made of dots, for an empty page. Each row is a text in which
/// `#` is a dot and anything else is empty.
///
/// ```dart
/// const NothingDotPicture([
///   '.......#',
///   '......##',
///   '#....##.',
///   '##..##..',
///   '.####...',
///   '..##....',
/// ])
/// ```
///
/// {@category Display}
class NothingDotPicture extends StatelessWidget {
  /// The picture in [rows].
  const NothingDotPicture(
    this.rows, {
    super.key,
    this.dot = 5,
    this.gap,
    this.color,
    this.semanticLabel,
  });

  /// The rows, from the top.
  final List<String> rows;

  /// The width of a dot.
  final double dot;

  /// The space between two dots; null is almost half a dot.
  final double? gap;

  /// The colour of the dots; null takes that of the text around it.
  final Color? color;

  /// What it shows, for a screen reader; null for a picture beside a text that
  /// says the same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final across = rows.fold(0, (most, row) => math.max(most, row.length));
    final step = dot + (gap ?? dot * 0.45);
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: CustomPaint(
        size: Size(
          math.max(0, across * step - step + dot),
          math.max(0, rows.length * step - step + dot),
        ),
        painter: _Dots(
          rows,
          dot,
          step,
          color ??
              DefaultTextStyle.of(context).style.color ??
              NothingTheme.of(context).colors.ink,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', rows.length))
      ..add(DoubleProperty('dot', dot, defaultValue: 5.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Dots extends CustomPainter {
  const _Dots(this.rows, this.dot, this.step, this.color);

  final List<String> rows;
  final double dot, step;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (row[x] != '#') continue;
        canvas.drawCircle(
          Offset(x * step + dot / 2, y * step + dot / 2),
          dot / 2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      !listEquals(old.rows, rows) ||
      old.dot != dot ||
      old.step != step ||
      old.color != color;
}
