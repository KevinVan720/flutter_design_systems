import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// WeUI's sign for work that goes on: a thin ring that fades away behind its
/// round end, one turn a second. Under Reduce Motion it stands. Not exported.
class WeRing extends StatefulWidget {
  /// A ring as wide as [size].
  const WeRing({super.key, this.size = 16, this.color, this.weight = 0.0875});

  /// How wide it is.
  final double size;

  /// Its colour; the icons' when null.
  final Color? color;

  /// How thick its line is, as a share of [size].
  final double weight;

  @override
  State<WeRing> createState() => _WeRingState();
}

class _WeRingState extends State<WeRing> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (rawReduceMotionOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _RingPainter(
        _clock,
        widget.color ?? IconTheme.of(context).color ?? const Color(0xFF606060),
        widget.weight,
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.clock, this.color, this.weight) : super(repaint: clock);

  final Animation<double> clock;
  final Color color;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final wide = size.width * weight, box = Offset.zero & size;
    final ring = box.deflate(wide / 2);
    Color at(double share) => color.withValues(alpha: color.a * share);
    ui.Shader fall(double from, double to) => ui.Gradient.linear(
      Offset(0, size.height * 0.08),
      Offset(0, size.height * 0.95),
      [at(from), at(to)],
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = wide;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      // It begins with the bright end on the right.
      ..rotate((clock.value + 0.25) * 2 * math.pi)
      ..translate(-size.width / 2, -size.height / 2)
      // Down the left side it fades to three tenths, up the right one to
      // nothing.
      ..drawArc(
        ring,
        -math.pi / 2,
        -math.pi,
        false,
        line..shader = fall(1, 0.3),
      )
      ..drawArc(ring, -math.pi / 2, math.pi, false, line..shader = fall(0, 0.3))
      ..drawArc(
        Rect.fromCircle(center: ring.topCenter, radius: wide / 2),
        -math.pi / 2,
        math.pi,
        true,
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.weight != weight;
}
