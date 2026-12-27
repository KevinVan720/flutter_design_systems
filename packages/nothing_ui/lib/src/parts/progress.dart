import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/drift.dart';
import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dots.dart';

/// How far some work has come: a row of dots, filled as far
/// as it has come.
///
/// With a null [value] a piece runs along it; under Reduce Motion it
/// stands still.
///
/// {@category Feedback}
class NothingProgressBar extends StatefulWidget {
  /// A bar at [value], 0 to 1.
  const NothingProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.progressStyle]: the value's bar
  /// ([NothingStyle.backgroundColor]) and the least size, whose height is the
  /// dots'.
  final NothingStyle? style;

  @override
  State<NothingProgressBar> createState() => _NothingProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingProgressBarState extends State<NothingProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..addListener(_ran);

  // Whether a bar nobody knows the end of may run: not on a covered page.
  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
  }

  @override
  void didUpdateWidget(NothingProgressBar old) {
    super.didUpdateWidget(old);
    _aim();
  }

  void _aim() {
    final runs =
        widget.value == null &&
        !rawReduceMotionOf(context) &&
        NothingSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      NothingDrift.add(_look);
      _run.repeat();
    } else {
      NothingDrift.remove(_look);
      _run.stop();
    }
  }

  bool get _inView => switch (context.findRenderObject()) {
    final RenderBox box => nothingInView(box),
    _ => false,
  };

  // It rests while it is scrolled away, and goes on when it is back.
  void _ran() {
    if (!_inView) _run.stop();
  }

  void _look(double ms) {
    if (!_run.isAnimating && _inView) _run.repeat();
  }

  @override
  void dispose() {
    NothingDrift.remove(_look);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final part = NothingPart(context, [
        widget.style,
        NothingTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 8;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: _bar(context, part, height, details.fraction),
      );
    },
  );

  Widget _bar(
    BuildContext context,
    NothingPart part,
    double height,
    double? fraction,
  ) {
    Widget from(double start, double end) => CustomPaint(
      size: Size(double.infinity, height),
      painter: _RowOfDots(
        start,
        end,
        on: part.look.backgroundColor ?? part.colors.ink,
        off: part.colors.dotOff,
        fromRight: part.direction == TextDirection.rtl,
      ),
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: still ? Duration.zero : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => from(0, value),
      );
    }
    if (still) return from(0.3, 0.7);
    return AnimatedBuilder(
      animation: _run,
      builder: (context, _) {
        final head = Curves.easeInOut.transform(_run.value) * 1.4;
        return from((head - 0.4).clamp(0.0, 1.0), head.clamp(0.0, 1.0));
      },
    );
  }
}

// Dots as wide as the row is high, those between [start] and [end] filled; the
// last is as strong as its share.
class _RowOfDots extends CustomPainter {
  const _RowOfDots(
    this.start,
    this.end, {
    required this.on,
    required this.off,
    required this.fromRight,
  });

  final double start, end;
  final Color on, off;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = size.height;
    final count = math.max(
      2,
      ((size.width + dot * 0.75) / (dot * 1.75)).floor(),
    );
    final step = (size.width - dot) / (count - 1);
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final share =
          (math.min(end * count, i + 1.0) - math.max(start * count, i * 1.0))
              .clamp(0.0, 1.0);
      final x = dot / 2 + i * step;
      canvas.drawCircle(
        Offset(fromRight ? size.width - x : x, dot / 2),
        dot / 2,
        paint..color = Color.lerp(off, on, share)!,
      );
    }
  }

  @override
  bool shouldRepaint(_RowOfDots old) =>
      old.start != start ||
      old.end != end ||
      old.on != on ||
      old.off != off ||
      old.fromRight != fromRight;
}

/// Work whose end nobody knows: a square of dots that light up in turn.
///
/// {@category Feedback}
class NothingSpinner extends StatelessWidget {
  /// Dots in a square [size] wide.
  const NothingSpinner({
    super.key,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// How wide it is.
  final double size;

  /// What a screen reader says; the localized "Loading" when null.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.progressStyle]: the dots' colour.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = NothingPart(context, [
        style,
        NothingTheme.of(context).progressStyle,
      ], const {});
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: NothingDotsAtWork(
            dot: size * 0.2,
            gap: size * 0.15,
            color: part.iconInk(part.colors.ink),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
