import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawLinearGradient,
        RawRadialGradient,
        RawCorner,
        RawClipRRect,
        paintSoftShadow;

import '../../chrome_metrics.dart';
import '../../theme.dart';
import '../host.dart';
import '../../parts/styled.dart';

/// A picture ([image]) that fades in over a dark background with soft colours. The background comes from the [seed],
/// such as a title, so that the same one always looks the same. Without a picture it stays.
///
/// With [aspect] the width gives the height. [child] is over the picture in light text, as for a duration. A screen
/// reader reads the [label], or nothing without one.
///
/// ```dart
/// FrostedMedia(image: NetworkImage(cover), seed: 'Lisbon in May', aspect: 16 / 9, label: 'Lisbon in May')
/// ```
///
/// ```dart
/// FrostedMedia(seed: 'Harbor Transit', aspect: 1, radius: FrostedCorners.r10)
/// ```
class FrostedMedia extends StatelessWidget {
  /// A picture with a background from [seed].
  const FrostedMedia({
    this.image,
    this.seed = '',
    this.aspect,
    this.radius,
    this.fit = BoxFit.cover,
    this.label,
    this.child,
    this.style,
    super.key,
  });

  /// The picture; null shows only the background.
  final ImageProvider? image;

  /// The text from which the background is made.
  final String seed;

  /// The width divided by the height; null uses the height that there is.
  final double? aspect;

  /// The corner radius; null uses 14.
  final double? radius;

  /// How the picture fills the space.
  final BoxFit fit;

  /// What a screen reader reads; null for nothing.
  final String? label;

  /// What is over the picture, in light text.
  final Widget? child;

  /// Its style, over [FrostedComponentThemes.media], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.media],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final night = FrostedTheme.darkOf(context);
    final corners = BorderRadius.circular(
      radius ?? t.corner(RawCorner.medium, FrostedCorners.r14),
    );
    final duration = FrostedMotion.of(context).base;
    final photo = image;
    Widget picture = RawClipRRect(
      borderRadius: corners,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _GroundPainter(seed: seed, night: night),
          ),
          if (photo != null)
            Image(
              image: photo,
              fit: fit,
              gaplessPlayback: true,
              frameBuilder: (context, picture, frame, sync) => AnimatedOpacity(
                opacity: sync || frame != null ? 1 : 0,
                duration: duration,
                child: picture,
              ),
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corners,
              border: Border.all(
                color: t.glass.edge,
                width: FrostedChromeMetrics.outline,
              ),
            ),
          ),
        ],
      ),
    );
    picture = label == null
        ? ExcludeSemantics(child: picture)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: picture),
          );
    final over = child;
    final framed = over == null
        ? picture
        : Stack(
            fit: StackFit.passthrough,
            children: [
              picture,
              FrostedMediaBackground(child: over),
            ],
          );
    final ratio = aspect;
    return ratio == null
        ? framed
        : AspectRatio(aspectRatio: ratio, child: framed);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('seed', seed, defaultValue: ''))
      ..add(DoubleProperty('aspect', aspect, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(EnumProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// Draws the background of a picture from its [seed]: a dark colour with three soft patches and a band of light.
class _GroundPainter extends CustomPainter {
  _GroundPainter({required this.seed, required this.night});

  final String seed;
  final FrostedThemeData night;

  /// The seed as a number, small enough to be the same on every platform.
  int get _hash {
    var h = 7;
    for (final unit in seed.codeUnits) {
      h = (h * 31 + unit) & 0x7fffffff;
    }
    return h;
  }

  /// A number from 0 up to 1, made from the seed and a [salt].
  double _unit(int salt) {
    final v = math.sin(_hash * 12.9898 + salt * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final side = size.shortestSide;
    final lights = night.lights;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [night.colorScheme.background, night.colorScheme.surfaceAlt],
        ).createShader(rect),
    );
    final washes = [lights.lilac, lights.rose, lights.peach];
    for (var i = 0; i < washes.length; i++) {
      final at = Offset(
        size.width * (0.1 + 0.8 * _unit(i * 3 + 1)),
        size.height * (0.05 + 0.7 * _unit(i * 3 + 2)),
      );
      final reach = side * (0.4 + 0.5 * _unit(i * 3 + 3));
      final wash = washes[i];
      canvas.drawCircle(
        at,
        reach,
        Paint()
          ..shader = RawRadialGradient(
            colors: [
              wash.withValues(alpha: (0.7 * lights.strength).clamp(0.0, 1.0)),
              wash.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: at, radius: reach)),
      );
    }
    final prism = night.hues.iris;
    paintSoftShadow(
      canvas,
      RRect.fromRectAndRadius(rect, Radius.zero),
      shape: _Ribbon(
        lift: 0.35 + 0.3 * _unit(11),
        sway: 0.06 + 0.1 * _unit(12),
        turn: _unit(13) * math.pi * 2,
      ),
      color: prism.a,
      sigma: side * 0.08,
      shader: RawLinearGradient(
        colors: [
          prism.a.withValues(alpha: 0.55),
          prism.b.withValues(alpha: 0.45),
        ],
      ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.seed != seed || old.night != night;
}

/// The outline of a wavy band with round ends across a picture, [lift] of its height from the top.
@immutable
class _Ribbon extends ShapeBorder {
  const _Ribbon({required this.lift, required this.sway, required this.turn});

  final double lift;

  /// How far the band goes up and down, as a share of the picture's height.
  final double sway;

  /// Where in its wave the band begins, in radians.
  final double turn;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final side = rect.shortestSide, half = side * 0.08;
    final line = [
      rect.topLeft + Offset(-side * 0.1, rect.height * lift),
      for (var step = 1; step <= 8; step++)
        rect.topLeft +
            Offset(
              rect.width * step / 8,
              rect.height * (lift + sway * math.sin(step * 0.9 + turn)),
            ),
    ];
    // From the middle of the band to its lower edge, square to each piece.
    final down = [
      for (var i = 1; i < line.length; i++)
        Offset(line[i - 1].dy - line[i].dy, line[i].dx - line[i - 1].dx) *
            (half / (line[i] - line[i - 1]).distance),
    ];
    // At a bend the edges of two pieces meet in a point.
    final edge = [
      down.first,
      for (var i = 1; i < down.length; i++)
        (down[i - 1] + down[i]) *
            (2 * half * half / (down[i - 1] + down[i]).distanceSquared),
      down.last,
    ];
    final round = Radius.circular(half);
    return Path()
      ..addPolygon([
        for (var i = 0; i < line.length; i++) line[i] + edge[i],
      ], false)
      ..arcToPoint(line.last - edge.last, radius: round, clockwise: false)
      ..extendWithPath(
        Path()..addPolygon([
          for (var i = line.length - 1; i >= 0; i--) line[i] - edge[i],
        ], false),
        Offset.zero,
      )
      ..arcToPoint(line.first + edge.first, radius: round, clockwise: false)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _Ribbon &&
      other.lift == lift &&
      other.sway == sway &&
      other.turn == turn;

  @override
  int get hashCode => Object.hash(lift, sway, turn);
}
