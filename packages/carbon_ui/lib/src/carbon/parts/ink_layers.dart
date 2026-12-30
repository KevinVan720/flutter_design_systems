/// A frame that cuts off its content, and a coloured background.
library;

import 'package:flutter/widgets.dart';

import '../layer.dart';

/// A frame around rows that cuts them off at its outline, such as a row that is swiped. Its border is above the rows.
class CarbonWallFrame extends StatelessWidget {
  /// A frame of [decoration] around [child].
  const CarbonWallFrame({
    super.key,
    required this.decoration,
    required this.child,
  });

  /// What it draws.
  final CarbonDecoration decoration;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return CustomPaint(
      painter: CarbonDecorationPainter(
        decoration: CarbonDecoration(
          fill: decoration.fill,
          overlayColor: decoration.overlayColor,
          round: decoration.round,
          radii: decoration.radii,
          shape: decoration.shape,
          shadows: decoration.shadows,
        ),
        textDirection: direction,
      ),
      foregroundPainter: CarbonDecorationPainter(
        decoration: CarbonDecoration(
          edge: decoration.edge,
          stroke: decoration.stroke,
          rules: decoration.rules,
          round: decoration.round,
          radii: decoration.radii,
          shape: decoration.shape,
        ),
        textDirection: direction,
      ),
      child: ClipPath(clipper: _Outline(decoration, direction), child: child),
    );
  }
}

class _Outline extends CustomClipper<Path> {
  const _Outline(this.ink, this.direction);

  final CarbonDecoration ink;
  final TextDirection direction;

  @override
  Path getClip(Size size) =>
      carbonDecorationOutline(ink, Offset.zero & size, direction);

  @override
  bool shouldReclip(_Outline old) =>
      old.ink != ink || old.direction != direction;
}

/// A background of [color] behind [child], which can reach outside it.
class CarbonBackground extends StatelessWidget {
  /// A background of [color] behind [child].
  const CarbonBackground({
    super.key,
    required this.color,
    required this.child,
    this.radius = 0,
    this.bleed = EdgeInsets.zero,
  });

  /// The colour; null for none.
  final Color? color;

  /// What is on it.
  final Widget child;

  /// The radius of its corners.
  final double radius;

  /// How far it reaches outside [child] on each side.
  final EdgeInsets bleed;

  @override
  Widget build(BuildContext context) {
    final wash = color;
    final painter = wash == null || wash.a == 0
        ? null
        : CarbonDecorationPainter(
            decoration: CarbonDecoration(
              fill: wash,
              radii: BorderRadiusDirectional.all(Radius.circular(radius)),
            ),
            textDirection: Directionality.of(context),
          );
    if (bleed == EdgeInsets.zero || painter == null) {
      return CustomPaint(painter: painter, child: child);
    }
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Positioned(
          left: -bleed.left,
          top: -bleed.top,
          right: -bleed.right,
          bottom: -bleed.bottom,
          child: CustomPaint(painter: painter),
        ),
        child,
      ],
    );
  }
}
