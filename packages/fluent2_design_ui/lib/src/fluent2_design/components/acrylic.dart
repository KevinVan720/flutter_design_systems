import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Blurs what is behind [child], with the theme's [Fluent2ThemeData.acrylic].
/// It is solid instead with [solid] or [Fluent2ThemeData.solidAcrylic].
///
/// ```dart
/// Fluent2Acrylic(child: Row(children: commands))
/// ```
class Fluent2Acrylic extends StatelessWidget {
  /// Acrylic behind [child].
  const Fluent2Acrylic({
    required this.child,
    this.radius = BorderRadius.zero,
    this.solid = false,
    super.key,
  });

  /// The content.
  final Widget child;

  /// The corners it is clipped to.
  final BorderRadiusGeometry radius;

  /// Uses the solid fallback colour instead of a blur.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final a = t.acrylic;
    if (solid || t.solidAcrylic) {
      return ClipRRect(
        borderRadius: radius,
        child: ColoredBox(color: a.fallback, child: child),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: a.blur, sigmaY: a.blur),
        child: CustomPaint(
          painter: _AcrylicPainter(
            fill: a.fill,
            noise:
                (t.isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
                    .withValues(alpha: a.noiseOpacity),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'radius',
          radius,
          defaultValue: BorderRadius.zero,
        ),
      )
      ..add(FlagProperty('solid', value: solid, ifTrue: 'solid'));
  }
}

/// Paints the colour and the noise over the blur.
class _AcrylicPainter extends CustomPainter {
  _AcrylicPainter({required this.fill, required this.noise});

  final Color fill;
  final Color noise;

  static const double _tile = 64;
  static final Float32List _grains = () {
    final random = math.Random(7);
    const count = 240;
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[i * 2] = random.nextDouble() * _tile;
      points[i * 2 + 1] = random.nextDouble() * _tile;
    }
    return points;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    if (noise.a == 0) return;
    final grain = Paint()
      ..color = noise
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.square;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += _tile) {
      for (var x = 0.0; x < size.width; x += _tile) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawRawPoints(ui.PointMode.points, _grains, grain);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AcrylicPainter old) =>
      old.fill != fill || old.noise != noise;
}
