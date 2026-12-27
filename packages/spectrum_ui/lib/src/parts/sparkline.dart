import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small line without axes, beside a figure or in a row: which way it went.
///
/// ```dart
/// const SpectrumSparkline(
///   semanticLabel: 'Visits, rising',
///   values: [12, 14, 13, 18, 17, 22],
/// )
/// ```
///
/// {@category Charts}
class SpectrumSparkline extends StatelessWidget {
  /// A line through [values].
  const SpectrumSparkline({
    super.key,
    required this.values,
    this.semanticLabel,
    this.width = 96,
    this.height = 28,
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

  /// Its look over [SpectrumThemeData.sparklineStyle]: the line
  /// ([SpectrumStyle.foregroundColor]).
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).sparklineStyle,
    ], const {});
    final line = SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: CustomPaint(
        painter: _LinePainter(
          values: values,
          line: part.ink(part.colors.accent[900]),
          end: part.ink(part.colors.accent[900]),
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
      ..add(IterableProperty<double>('values', values))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 96.0))
      ..add(DoubleProperty('height', height, defaultValue: 28.0))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.values,
    required this.line,
    required this.end,
    required this.mirrored,
  });

  final List<double> values;
  final Color line, end;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final low = values.reduce(math.min), high = values.reduce(math.max);
    const room = 3.5;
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
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = line,
      )
      ..drawCircle(at(values.length - 1), 2.75, Paint()..color = end);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      !listEquals(old.values, values) ||
      old.line != line ||
      old.end != end ||
      old.mirrored != mirrored;
}
