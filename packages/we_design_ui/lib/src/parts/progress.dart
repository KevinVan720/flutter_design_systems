import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/drift.dart';
import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'ring.dart';

/// How far some work has come: a thin line, green as far as it has come.
///
/// With a null [value] a piece runs along it; under Reduce Motion it
/// stands still.
///
/// {@category Feedback}
class WeProgressBar extends StatefulWidget {
  /// A bar at [value], 0 to 1.
  const WeProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [WeThemeData.progressStyle]: the value's line
  /// ([WeStyle.backgroundColor]) and the least size, whose height is the
  /// line's.
  final WeStyle? style;

  @override
  State<WeProgressBar> createState() => _WeProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeProgressBarState extends State<WeProgressBar>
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
  void didUpdateWidget(WeProgressBar old) {
    super.didUpdateWidget(old);
    _aim();
  }

  void _aim() {
    final runs =
        widget.value == null &&
        !rawReduceMotionOf(context) &&
        WeSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      WeDrift.add(_look);
      _run.repeat();
    } else {
      WeDrift.remove(_look);
      _run.stop();
    }
  }

  bool get _inView => switch (context.findRenderObject()) {
    final RenderBox box => weInView(box),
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
    WeDrift.remove(_look);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final part = WePart(context, [
        widget.style,
        WeTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 3;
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
    WePart part,
    double height,
    double? fraction,
  ) {
    final c = part.colors;
    Widget from(double start, double end) => CustomPaint(
      size: Size(double.infinity, height),
      painter: _LinePainter(
        start,
        end,
        on: part.look.backgroundColor ?? c.accent,
        off: WeGround.isCard(context) ? c.page : c.line,
        fromRight: part.direction == TextDirection.rtl,
      ),
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: still ? Duration.zero : weSlow,
        curve: weEase,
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

// A line with square ends, filled from [start] to [end].
class _LinePainter extends CustomPainter {
  const _LinePainter(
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
    final paint = Paint();
    canvas.drawRect(Offset.zero & size, paint..color = off);
    final from = (fromRight ? 1 - end : start) * size.width;
    canvas.drawRect(
      Rect.fromLTWH(from, 0, (end - start) * size.width, size.height),
      paint..color = on,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.start != start ||
      old.end != end ||
      old.on != on ||
      old.off != off ||
      old.fromRight != fromRight;
}

/// Work whose end nobody knows: a thin ring that turns once a second.
///
/// {@category Feedback}
class WeSpinner extends StatelessWidget {
  /// A ring [size] wide.
  const WeSpinner({super.key, this.size = 20, this.semanticLabel, this.style});

  /// How wide it is.
  final double size;

  /// What a screen reader says; the localized "Loading" when null.
  final String? semanticLabel;

  /// Its look over [WeThemeData.progressStyle]: the ring's colour.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = WePart(context, [
        style,
        WeTheme.of(context).progressStyle,
      ], const {});
      return WeRing(size: size, color: part.iconInk(part.colors.inkMuted));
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
