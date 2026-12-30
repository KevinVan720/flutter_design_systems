import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { block, text, circle }

/// A grey shape in the place of something that is loading.
///
/// ```dart
/// const Row(
///   spacing: 12,
///   children: [
///     SpectrumSkeleton.circle(size: 32),
///     Expanded(child: SpectrumSkeleton.text()),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class SpectrumSkeleton extends StatefulWidget {
  /// A box, for a picture or a card.
  const SpectrumSkeleton({
    super.key,
    this.width,
    this.height = 96,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block,
       textStyle = null;

  /// A line of text.
  const SpectrumSkeleton.text({
    super.key,
    this.width,
    this.textStyle,
    this.semanticLabel,
    this.style,
  }) : height = 0,
       _kind = _Kind.text;

  /// A circle, for an avatar.
  const SpectrumSkeleton.circle({
    super.key,
    double size = 24,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       textStyle = null,
       _kind = _Kind.circle;

  /// The width; all the available space when null.
  final double? width;

  /// The height.
  final double height;

  /// The text style, which sets the height of a line; the [DefaultTextStyle]
  /// when null.
  final TextStyle? textStyle;

  /// The name for a screen reader, such as "Loading"; null says nothing. Set it
  /// on only one of several.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.skeletonStyle].
  ///
  /// Uses only `backgroundColor` and `borderRadius`.
  final SpectrumStyle? style;

  final _Kind _kind;

  @override
  State<SpectrumSkeleton> createState() => _SpectrumSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumSkeletonState extends State<SpectrumSkeleton>
    with SingleTickerProviderStateMixin {
  // Every skeleton is at the same moment of the same 2 s.
  static const _turn = 2000;
  late final Ticker _ticker = createTicker(_step);
  final ValueNotifier<double> _at = ValueNotifier(0);
  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final runs = !rawReduceMotionOf(context) && SpectrumSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      _ticker.start();
    } else {
      _ticker.stop();
      _at.value = 0;
    }
  }

  void _step(Duration _) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !spectrumInView(box)) return;
    final now = SchedulerBinding.instance.currentFrameTimeStamp.inMilliseconds;
    _at.value = Curves.easeInOut.transform(now % _turn / _turn);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      widget.style,
      SpectrumTheme.of(context).skeletonStyle,
    ], const {});
    final c = part.colors;
    final kind = widget._kind;
    final words = widget.textStyle ?? DefaultTextStyle.of(context).style;
    final line = MediaQuery.textScalerOf(context).scale(words.fontSize ?? 14);
    final height = kind == _Kind.text ? line * 1.2 : widget.height;
    final grey = part.look.backgroundColor ?? c.gray[100];
    final block = LimitedBox(
      maxWidth: 160,
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: height,
        child: CustomPaint(
          painter: _Light(
            at: _at,
            low: grey,
            high: _runs ? c.gray[c.isDark ? 300 : 25] : grey,
            corners:
                part.look.borderRadius?.resolve(part.direction) ??
                BorderRadius.circular(switch (kind) {
                  _Kind.block => part.corners.control,
                  _Kind.text => part.corners.box,
                  _Kind.circle => height / 2,
                }),
          ),
        ),
      ),
    );
    // As high as the line it stands for, so that nothing jumps.
    final whole = kind == _Kind.text
        ? Padding(
            padding: EdgeInsets.symmetric(
              vertical: math.max(0, line * ((words.height ?? 1.2) - 1.2) / 2),
            ),
            child: block,
          )
        : block;
    final label = widget.semanticLabel;
    return label == null
        ? ExcludeSemantics(child: whole)
        : Semantics(container: true, label: label, child: whole);
  }
}

// A grey three times as wide as the box, with the light in its middle third,
// that goes over it from one side to the other.
class _Light extends CustomPainter {
  _Light({
    required this.at,
    required this.low,
    required this.high,
    required this.corners,
  }) : super(repaint: at);

  final ValueListenable<double> at;
  final Color low, high;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final paint = Paint()..color = low;
    if (low != high) {
      paint.shader =
          LinearGradient(
            colors: [low, high, low],
            stops: const [0.33, 0.495, 0.66],
          ).createShader(
            Rect.fromLTWH(
              -2 * size.width * (1 - at.value),
              0,
              size.width * 3,
              size.height,
            ),
          );
    }
    canvas.drawRRect(corners.toRRect(box).scaleRadii(), paint);
  }

  @override
  bool shouldRepaint(_Light old) =>
      old.at != at ||
      old.low != low ||
      old.high != high ||
      old.corners != corners;
}
