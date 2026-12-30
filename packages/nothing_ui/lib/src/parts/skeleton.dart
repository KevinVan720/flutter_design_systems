import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/drift.dart';
import '../surface/sight.dart';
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
///     NothingSkeleton.circle(),
///     Expanded(child: NothingSkeleton.text(semanticLabel: 'Loading')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class NothingSkeleton extends StatefulWidget {
  /// A rectangle of [width] and [height], for a picture or a card.
  const NothingSkeleton({
    super.key,
    this.width,
    this.height = 96,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block;

  /// A line of text, as high as the text would be.
  const NothingSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = 11,
       _kind = _Kind.text;

  /// A circle, for an avatar or a round button.
  const NothingSkeleton.circle({
    super.key,
    double size = 36,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       _kind = _Kind.circle;

  /// The width; null fills the width there is, or takes 160 in a [Row].
  final double? width;

  /// The height.
  final double height;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.skeletonStyle]: the colour
  /// ([NothingStyle.backgroundColor]) and the corners.
  final NothingStyle? style;

  final _Kind _kind;

  @override
  State<NothingSkeleton> createState() => _NothingSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, ifNull: 'fills'))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

enum _Kind { block, text, circle }

class _NothingSkeletonState extends State<NothingSkeleton> {
  // Where the wave is at the skeleton's left edge, in turns.
  final ValueNotifier<double> _wave = ValueNotifier(0);
  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final runs = !rawReduceMotionOf(context) && NothingSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    runs ? _Clock.add(_step) : _Clock.remove(_step);
  }

  void _step() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !nothingInView(box)) return;
    final x = box.localToGlobal(Offset.zero).dx / _length;
    final mirrored = Directionality.of(context) == TextDirection.rtl;
    _wave.value = _Clock.ms / 2200 + (mirrored ? x : -x);
  }

  @override
  void dispose() {
    _Clock.remove(_step);
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      widget.style,
      NothingTheme.of(context).skeletonStyle,
    ], const {});
    final c = part.colors;
    final words = widget._kind == _Kind.text;
    final height = words
        ? MediaQuery.textScalerOf(context).scale(widget.height)
        : widget.height;
    final base = part.look.backgroundColor ?? c.dotOff;
    final block = LimitedBox(
      maxWidth: 160,
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: height,
        child: CustomPaint(
          painter: _BlockPainter(
            wave: _wave,
            low: Color.lerp(c.card, base, 0.55)!,
            high: base,
            radius:
                part.look.borderRadius?.resolve(part.direction).topLeft.x ??
                switch (widget._kind) {
                  _Kind.block => 13,
                  _Kind.text => height / 2,
                  _Kind.circle => height / 2,
                },
            mirrored: part.direction == TextDirection.rtl,
          ),
        ),
      ),
    );
    final label = widget.semanticLabel;
    return label == null
        ? ExcludeSemantics(child: block)
        : Semantics(container: true, label: label, child: block);
  }
}

// One clock for every skeleton, so that one wave goes through them all. It
// stands still while there is none.
abstract final class _Clock {
  static final Set<VoidCallback> _users = {};
  static double ms = 0;

  static void add(VoidCallback user) {
    if (_users.isEmpty) NothingDrift.add(_tick);
    _users.add(user);
  }

  static void remove(VoidCallback user) {
    if (_users.remove(user) && _users.isEmpty) NothingDrift.remove(_tick);
  }

  static void _tick(double step) {
    ms += step;
    for (final user in _users.toList(growable: false)) {
      user();
    }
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
