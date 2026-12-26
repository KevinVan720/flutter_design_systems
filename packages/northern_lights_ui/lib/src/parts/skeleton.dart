import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/drift.dart';
import '../light/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The place of something still loading, in the shape it will have.
///
/// A slow wave of grey goes through all of them on a page together. Build the
/// page's own layout from them and give one [semanticLabel] to say that it
/// loads.
///
/// ```dart
/// const Row(
///   spacing: 12,
///   children: [
///     AuroraSkeleton.circle(),
///     Expanded(child: AuroraSkeleton.text(semanticLabel: 'Loading')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class AuroraSkeleton extends StatefulWidget {
  /// A block [width] by [height], for a picture or a card.
  const AuroraSkeleton({
    super.key,
    this.width,
    this.height = 96,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block;

  /// The place of a line of words, as high as they are at the reader's text
  /// size.
  const AuroraSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = 11,
       _kind = _Kind.text;

  /// The place of an avatar or a round button.
  const AuroraSkeleton.circle({
    super.key,
    double size = 36,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       _kind = _Kind.circle;

  /// How wide it is; null fills the room, and is 160 in a [Row], which gives
  /// none.
  final double? width;

  /// How high it is.
  final double height;

  /// What a screen reader says for it; null, nothing.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.skeletonStyle]: its grey
  /// ([AuroraStyle.backgroundColor]) and its corners.
  final AuroraStyle? style;

  final _Kind _kind;

  @override
  State<AuroraSkeleton> createState() => _AuroraSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, ifNull: 'fills'))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

enum _Kind { block, text, circle }

class _AuroraSkeletonState extends State<AuroraSkeleton> {
  // Where the wave is at the skeleton's left edge, in turns.
  final ValueNotifier<double> _wave = ValueNotifier(0);
  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final runs = !rawReduceMotionOf(context) && AuroraSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    runs ? _Clock.add(_step) : _Clock.remove(_step);
  }

  void _step() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !auroraInView(box)) return;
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
    final part = AuroraPart(context, [
      widget.style,
      AuroraTheme.of(context).skeletonStyle,
    ], const {});
    final c = part.colors;
    final words = widget._kind == _Kind.text;
    final height = words
        ? MediaQuery.textScalerOf(context).scale(widget.height)
        : widget.height;
    final base = part.look.backgroundColor ?? c.track;
    final block = LimitedBox(
      maxWidth: 160,
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: height,
        child: CustomPaint(
          painter: _BlockPainter(
            wave: _wave,
            low: Color.lerp(c.panel, base, 0.55)!,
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
    if (_users.isEmpty) AuroraDrift.add(_tick);
    _users.add(user);
  }

  static void remove(VoidCallback user) {
    if (_users.remove(user) && _users.isEmpty) AuroraDrift.remove(_tick);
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
    final at = wave.value + (mirrored ? x : -x) / _length;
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
        ..shader = LinearGradient(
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
