import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/drift.dart';
import '../surface/sight.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How far some work has come, as a ring, or that it goes on when nobody knows
/// how far.
///
/// With a null [value] an arc runs round it; under Reduce Motion it stands
/// still.
///
/// ```dart
/// const SpectrumProgressCircle(semanticLabel: 'Loading files')
/// ```
///
/// {@category Feedback}
class SpectrumProgressCircle extends StatefulWidget {
  /// A ring at [value], 0 to 1.
  const SpectrumProgressCircle({
    super.key,
    this.value,
    this.size = SpectrumSize.m,
    this.dimension,
    this.staticColor,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// Small is 16 wide, medium 32 and large 64.
  final SpectrumSize size;

  /// How wide it is, where [size] does not fit.
  final double? dimension;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// What a screen reader calls it; the localized "Loading" when null.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.progressStyle]: the arc
  /// ([SpectrumStyle.foregroundColor]) and the ring under it
  /// ([SpectrumStyle.backgroundColor]).
  final SpectrumStyle? style;

  @override
  State<SpectrumProgressCircle> createState() => _SpectrumProgressCircleState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _SpectrumProgressCircleState extends State<SpectrumProgressCircle>
    with SingleTickerProviderStateMixin, SpectrumRunsInSight {
  @override
  bool get hasValue => widget.value != null;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel:
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, details) {
      final part = SpectrumPart(context, [
        widget.style,
        SpectrumTheme.of(context).progressStyle,
      ], const {});
      final own = widget.staticColor;
      final (wide, line) = switch (widget.size) {
        SpectrumSize.xs || SpectrumSize.s => (16.0, 2.0),
        SpectrumSize.m => (32.0, 3.0),
        SpectrumSize.l || SpectrumSize.xl => (64.0, 4.0),
      };
      final fraction = details.fraction;
      Widget ring(double from, double turn) => CustomPaint(
        size: Size.square(widget.dimension ?? part.px(wide)),
        painter: _Ring(
          from: from,
          turn: turn,
          line: line,
          track:
              part.look.backgroundColor ?? own?[300] ?? part.colors.gray[300],
          arc:
              part.look.foregroundColor ?? own?[900] ?? part.colors.accent[900],
        ),
      );
      if (fraction != null) return ring(0, fraction);
      if (rawReduceMotionOf(context)) return ring(0, 0.7);
      return AnimatedBuilder(
        animation: run,
        builder: (context, _) {
          final t = run.value;
          // The arc is 25 % of the ring, 80 % after 0.3 s, and 25 % again.
          final (a, b, share) = t < 0.3
              ? (0.25, 0.8, t / 0.3)
              : (0.8, 0.25, (t - 0.3) / 0.7);
          return ring(
            const Cubic(0.6, 0.1, 0.3, 0.9).transform(t),
            a + (b - a) * const Cubic(0.25, 0.1, 0.25, 1.3).transform(share),
          );
        },
      );
    },
  );
}

class _Ring extends CustomPainter {
  const _Ring({
    required this.from,
    required this.turn,
    required this.line,
    required this.track,
    required this.arc,
  });

  // Both as shares of a whole turn, from the top.
  final double from, turn;
  final double line;
  final Color track, arc;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(line / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(box, paint..color = track);
    if (turn <= 0) return;
    if (turn >= 1) {
      canvas.drawOval(box, paint..color = arc);
    } else {
      canvas.drawArc(
        box,
        (from - 0.25) * 2 * math.pi,
        turn * 2 * math.pi,
        false,
        paint..color = arc,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.from != from ||
      old.turn != turn ||
      old.line != line ||
      old.track != track ||
      old.arc != arc;
}

/// How far some work has come, as a bar with a name over it.
///
/// With a null [value] a piece runs along it; under Reduce Motion it stands
/// still.
///
/// ```dart
/// SpectrumProgressBar(labelText: 'Uploading', value: 0.4)
/// ```
///
/// {@category Feedback}
class SpectrumProgressBar extends StatefulWidget {
  /// A bar at [value], 0 to 1.
  const SpectrumProgressBar({
    super.key,
    required this.value,
    this.labelText,
    this.valueText,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// Its name, over it.
  final String? labelText;

  /// How far it has come in words, over its end; the share in percent when
  /// null and there is a [labelText].
  final String? valueText;

  /// How thick it is, 4 to 10, and how large its words are.
  final SpectrumSize size;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// What a screen reader calls it where it has no [labelText].
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.progressStyle]: the bar
  /// ([SpectrumStyle.foregroundColor]), the track under it
  /// ([SpectrumStyle.backgroundColor]) and the words' style.
  final SpectrumStyle? style;

  @override
  State<SpectrumProgressBar> createState() => _SpectrumProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _SpectrumProgressBarState extends State<SpectrumProgressBar>
    with SingleTickerProviderStateMixin, SpectrumRunsInSight {
  @override
  bool get hasValue => widget.value != null;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.labelText ?? widget.semanticLabel,
    builder: (context, details) {
      final part = SpectrumPart(
        context,
        [widget.style, SpectrumTheme.of(context).progressStyle],
        const {},
        size: widget.size,
      );
      final fraction = details.fraction;
      return SpectrumBar(
        part: part,
        labelText: widget.labelText,
        valueText: fraction == null
            ? null
            : widget.valueText ??
                  RawWidgetsLocalizations.of(context).formatPercent(fraction),
        staticColor: widget.staticColor,
        fill:
            part.look.foregroundColor ??
            widget.staticColor?[900] ??
            part.colors.fill(part.colors.accent),
        fraction: fraction,
        run: rawReduceMotionOf(context) ? null : run,
      );
    },
  );
}

/// The words over a bar and the bar: progress and a meter are drawn alike. Not
/// exported.
class SpectrumBar extends StatelessWidget {
  /// A bar filled to [fraction].
  const SpectrumBar({
    super.key,
    required this.part,
    required this.labelText,
    required this.valueText,
    required this.staticColor,
    required this.fill,
    required this.fraction,
    this.run,
  });

  /// Its size and style.
  final SpectrumPart part;

  /// Its name.
  final String? labelText;

  /// Its value in words.
  final String? valueText;

  /// Its colour on a picture.
  final SpectrumStaticColor? staticColor;

  /// The colour of the bar.
  final Color fill;

  /// How far it is filled; null for one that runs.
  final double? fraction;

  /// The clock of one that runs.
  final Animation<double>? run;

  @override
  Widget build(BuildContext context) {
    final words = part.text(
      part.words,
      staticColor?[1000] ?? part.colors.subdued,
    );
    final name = labelText;
    final value = valueText;
    final thick =
        part.look.minimumSize?.height ??
        part.px(switch (part.size) {
          SpectrumSize.xs || SpectrumSize.s => 4,
          SpectrumSize.m => 6,
          SpectrumSize.l => 8,
          SpectrumSize.xl => 10,
        });
    final track = DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color:
            part.look.backgroundColor ??
            staticColor?[300] ??
            part.colors.gray[300],
      ),
      child: SizedBox(
        height: thick,
        width: double.infinity,
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: _filled(context),
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.px(48),
        maxWidth: part.px(768),
      ),
      child: name == null
          ? track
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(child: Text(name, style: words)),
                      if (value != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 12),
                          child: Text(value, style: words),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height:
                      (part.height + part.px(4) - part.line) / 2 +
                      (part.scale == SpectrumScale.medium ? 1 : 2.5),
                ),
                track,
              ],
            ),
    );
  }

  Widget _filled(BuildContext context) {
    final box = DecoratedBox(
      decoration: ShapeDecoration(shape: const StadiumBorder(), color: fill),
    );
    final share = fraction;
    if (share != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: share),
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: spectrumEase,
        builder: (context, value, child) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value,
          child: child,
        ),
        child: box,
      );
    }
    Widget at(double from) => LayoutBuilder(
      builder: (context, room) => Stack(
        children: [
          PositionedDirectional(
            start: from * room.maxWidth,
            top: 0,
            bottom: 0,
            width: 0.7 * room.maxWidth,
            child: box,
          ),
        ],
      ),
    );
    final clock = run;
    if (clock == null) return at(0.15);
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) =>
          at(-0.7 + 1.7 * spectrumEase.transform(clock.value)),
    );
  }
}

/// A clock that runs while its piece is in sight and has something to show. Not
/// exported.
mixin SpectrumRunsInSight<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  /// The clock, 0 to 1.
  late final AnimationController run = AnimationController(
    vsync: this,
    duration: turnTime,
  )..addListener(_ran);

  /// How long a turn of the clock takes.
  Duration get turnTime => const Duration(seconds: 1);

  /// Whether it stands still: nothing is on its way, or it is known how far.
  bool get hasValue;

  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _aim();
  }

  void _aim() {
    final runs =
        !hasValue && !rawReduceMotionOf(context) && SpectrumSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      SpectrumDrift.add(_look);
      run.repeat();
    } else {
      SpectrumDrift.remove(_look);
      run.stop();
    }
  }

  bool get _inView => switch (context.findRenderObject()) {
    final RenderBox box => spectrumInView(box),
    _ => false,
  };

  // It rests while it is scrolled away, and goes on when it is back.
  void _ran() {
    if (!_inView) run.stop();
  }

  void _look(double ms) {
    if (!run.isAnimating && _inView) run.repeat();
  }

  @override
  void dispose() {
    SpectrumDrift.remove(_look);
    run.dispose();
    super.dispose();
  }
}
