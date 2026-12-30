import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A grey shape for something that is still loading.
///
/// Build the layout of the page from several of them, and give one a
/// [semanticLabel] that says it is loading.
///
/// ```dart
/// const Row(
///   spacing: 12,
///   children: [
///     HyperSkeleton.circle(),
///     Expanded(child: HyperSkeleton.text(semanticLabel: 'Loading')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class HyperSkeleton extends StatefulWidget {
  /// A rectangle of [width] and [height], for a picture or a card.
  const HyperSkeleton({
    super.key,
    this.width,
    this.height = 96,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block;

  /// A line of text, as high as the text would be.
  const HyperSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = 11,
       _kind = _Kind.text;

  /// A circle, for an avatar or a round button.
  const HyperSkeleton.circle({
    super.key,
    double size = 36,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       _kind = _Kind.circle;

  /// The width; null fills the width there is.
  final double? width;

  /// The height.
  final double height;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.skeletonStyle]: the colour
  /// ([HyperStyle.backgroundColor]) and the corners.
  final HyperStyle? style;

  final _Kind _kind;

  @override
  State<HyperSkeleton> createState() => _HyperSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, ifNull: 'fills'))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

enum _Kind { block, text, circle }

class _HyperSkeletonState extends State<HyperSkeleton>
    with SingleTickerProviderStateMixin {
  // Where the wave is at the skeleton's left edge, in turns.
  final ValueNotifier<double> _wave = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_step);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final runs = !rawReduceMotionOf(context);
    if (runs == _ticker.isActive) return;
    if (runs) {
      unawaited(_ticker.start());
    } else {
      _ticker.stop();
    }
  }

  void _step(Duration _) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final x = box.localToGlobal(Offset.zero).dx / _length;
    final mirrored = Directionality.of(context) == TextDirection.rtl;
    // Every skeleton reads the same clock, so that one wave goes through all.
    final time = SchedulerBinding.instance.currentFrameTimeStamp;
    _wave.value = time.inMilliseconds / 1600 + (mirrored ? x : -x);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      widget.style,
      HyperTheme.of(context).skeletonStyle,
    ], const {});
    final c = part.colors;
    final words = widget._kind == _Kind.text;
    final height = words
        ? MediaQuery.textScalerOf(context).scale(widget.height)
        : widget.height;
    final base = part.look.backgroundColor ?? part.ground.fillColor(c);
    final block = SizedBox(
      width: widget.width ?? double.infinity,
      height: height,
      child: CustomPaint(
        painter: _BlockPainter(
          wave: _wave,
          low: Color.lerp(part.ground.cardColor(c), base, 0.5)!,
          high: base,
          radius:
              part.look.borderRadius?.resolve(part.direction).topLeft.x ??
              switch (widget._kind) {
                _Kind.block => 16,
                _Kind.text => height / 2,
                _Kind.circle => height / 2,
              },
          mirrored: part.direction == TextDirection.rtl,
        ),
      ),
    );
    final label = widget.semanticLabel;
    return label == null
        ? ExcludeSemantics(child: block)
        : Semantics(label: label, child: block);
  }
}

// How far apart two crests of the wave are.
const double _length = 900;

class _BlockPainter extends CustomPainter {
  _BlockPainter({
    required this.wave,
    required this.low,
    required this.high,
    required this.radius,
    required this.mirrored,
  }) : super(repaint: wave);

  final ValueListenable<double> wave;
  final Color low, high;
  final double radius;
  final bool mirrored;

  Color _tone(double x) {
    // One of 240 moments: a browser keeps each different gradient.
    final now = (wave.value * 240).round() / 240;
    final at = now + (mirrored ? x : -x) / _length;
    return Color.lerp(low, high, 0.5 + 0.5 * math.cos(2 * math.pi * at))!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box,
        Radius.circular(math.min(radius, size.shortestSide / 2)),
      ),
      Paint()
        ..shader = RawLinearGradient(
          colors: [for (var i = 0; i <= 4; i++) _tone(size.width * i / 4)],
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.wave != wave ||
      old.low != low ||
      old.high != high ||
      old.radius != radius ||
      old.mirrored != mirrored;
}
