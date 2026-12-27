import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Nine dots in a square, of which one after the other shines, from the start
/// corner to the opposite one: work that goes on. Under Reduce Motion they
/// stand, the diagonal full. Not exported.
class NothingDotsAtWork extends StatefulWidget {
  /// Dots [dot] wide, [gap] apart.
  const NothingDotsAtWork({
    super.key,
    this.dot = 4,
    this.gap = 3,
    required this.color,
  });

  /// How wide a dot is.
  final double dot;

  /// The room between two.
  final double gap;

  /// Their colour.
  final Color color;

  @override
  State<NothingDotsAtWork> createState() => _NothingDotsAtWorkState();
}

class _NothingDotsAtWorkState extends State<NothingDotsAtWork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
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
      size: Size.square(widget.dot * 3 + widget.gap * 2),
      painter: _DotsPainter(
        _clock,
        widget.dot,
        widget.gap,
        widget.color,
        still: rawReduceMotionOf(context),
        fromRight: Directionality.maybeOf(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(
    this.clock,
    this.dot,
    this.gap,
    this.color, {
    required this.still,
    required this.fromRight,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final double dot, gap;
  final Color color;
  final bool still, fromRight;

  // Full at three tenths of its turn, faint from seven tenths on.
  static double _shine(double t) => t < 0.3
      ? 0.2 + 0.8 * t / 0.3
      : t < 0.7
      ? 1 - 0.8 * (t - 0.3) / 0.4
      : 0.2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 3; column++) {
        final late = (row + column) * 0.09 / 1.1;
        final strength = still
            ? (row == column ? 1.0 : 0.3)
            : _shine((clock.value - late) % 1);
        final x = (fromRight ? 2 - column : column) * (dot + gap) + dot / 2;
        canvas.drawCircle(
          Offset(x, row * (dot + gap) + dot / 2),
          dot / 2,
          paint..color = color.withValues(alpha: color.a * strength),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.color != color ||
      old.dot != dot ||
      old.gap != gap ||
      old.still != still ||
      old.fromRight != fromRight;
}
