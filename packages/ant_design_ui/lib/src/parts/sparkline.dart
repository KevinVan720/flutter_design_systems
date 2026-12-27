import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A small line without axes, beside a figure or in a row: which way it went.
///
/// ```dart
/// const AntSparkline(
///   semanticLabel: 'Visits, rising',
///   values: [12, 14, 13, 18, 17, 22],
/// )
/// ```
///
/// {@category Charts}
class AntSparkline extends StatelessWidget {
  /// A line through [values].
  const AntSparkline({
    super.key,
    required this.values,
    this.semanticLabel,
    this.width = 96,
    this.height = 28,
    this.filled = false,
    this.style,
  });

  /// The values, the oldest first.
  final List<double> values;

  /// What the line says, for a screen reader; null, nothing: where words
  /// beside it say it already.
  final String? semanticLabel;

  /// How wide it is; null fills the room.
  final double? width;

  /// How high it is.
  final double height;

  /// Whether the field under the line is full.
  final bool filled;

  /// Its look over [AntThemeData.sparklineStyle]: the line
  /// ([AntStyle.foregroundColor]).
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).sparklineStyle,
    ], const {});
    final line = SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: CustomPaint(
        painter: _LinePainter(
          values: values,
          line: part.ink(antSeriesColor(part, 0)),
          filled: filled,
          mirrored: part.direction == TextDirection.rtl,
        ),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: line)
        : Semantics(label: semanticLabel, image: true, child: line);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('values', values.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.values,
    required this.line,
    required this.filled,
    required this.mirrored,
  });

  final List<double> values;
  final Color line;
  final bool filled, mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final least = values.reduce(math.min), high = values.reduce(math.max);
    // A full field begins at nothing.
    final low = filled ? math.min(0.0, least) : least;
    const room = 0.5;
    final wide = size.width - 2 * room, tall = size.height - 2 * room;
    Offset at(int i) {
      final x = values.length < 2 ? 1.0 : i / (values.length - 1);
      final y = high == low ? 0.5 : (values[i] - low) / (high - low);
      return Offset(
        room + wide * (mirrored ? 1 - x : x),
        room + tall * (1 - y),
      );
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    if (filled) {
      path
        ..lineTo(at(values.length - 1).dx, size.height)
        ..lineTo(at(0).dx, size.height)
        ..close();
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = filled ? line.withValues(alpha: line.a * 0.85) : line,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      !listEquals(old.values, values) ||
      old.line != line ||
      old.filled != filled ||
      old.mirrored != mirrored;
}
