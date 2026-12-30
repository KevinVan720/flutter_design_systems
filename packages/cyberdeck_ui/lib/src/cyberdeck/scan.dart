/// How something appears and disappears in Cyberpunk: through horizontal lines,
/// behind a line that moves over it, or between brackets.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'hud_marks.dart';
import 'theme.dart';

/// Lines across [area] with the distance [pitch], which fill the [share] of it,
/// from 0 to 1.
Path cyberdeckScanLines(
  Rect area,
  double share, {
  double pitch = CyberdeckSpacing.grid,
}) {
  final path = Path();
  if (share <= 0) return path;
  if (share >= 1) return path..addRect(area);
  for (var y = area.top; y < area.bottom; y += pitch) {
    path.addRect(Rect.fromLTWH(area.left, y, area.width, pitch * share));
  }
  return path;
}

/// Shows [child] through horizontal lines. One of two widgets that take turns
/// is shown at a time.
class CyberdeckScan extends StatelessWidget {
  /// [child], shown as far as [presence].
  const CyberdeckScan({
    super.key,
    required this.presence,
    this.covered,
    required this.child,
  });

  /// How much is shown, from 0 to 1.
  final Animation<double> presence;

  /// How far a newer widget covers it, from 0 to 1.
  final ValueGetter<double>? covered;

  /// What appears or disappears.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: _InLines(presence, covered), child: child);
}

class _InLines extends CustomClipper<Path> {
  _InLines(this.presence, this.covered) : super(reclip: presence);

  final Animation<double> presence;
  final ValueGetter<double>? covered;

  // Past the focus marks.
  static const double _beyond = 24;

  @override
  Path getClip(Size size) {
    final there = math.min(presence.value, 1 - (covered?.call() ?? 0));
    return cyberdeckScanLines(
      (Offset.zero & size).inflate(_beyond),
      there * 2 - 1,
    );
  }

  @override
  bool shouldReclip(_InLines old) => true;
}

/// Shows [child] behind a line that moves over it.
class CyberdeckSweep extends StatelessWidget {
  /// [child], shown as far as [presence].
  const CyberdeckSweep({
    super.key,
    required this.presence,
    required this.isAhead,
    required this.covered,
    required this.isUp,
    required this.color,
    required this.child,
  });

  /// How much is shown, from 0 to 1.
  final Animation<double> presence;

  /// Whether the line brings it. If not, the line takes it away.
  final bool isAhead;

  /// How far a newer widget covers it, from 0 to 1.
  final ValueGetter<double> covered;

  /// Whether the line moves up.
  final bool isUp;

  /// The colour of the line.
  final Color color;

  /// What appears or disappears.
  final Widget child;

  double _gone() {
    final there = presence.value.clamp(0.0, 1.0);
    return isAhead ? there : math.max(1 - there, covered());
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: isAhead
        ? _LinePainter(presence, _gone, isUp, color)
        : null,
    child: ClipRect(
      clipper: _BesideLine(presence, _gone, isUp, isAhead),
      child: child,
    ),
  );
}

class _BesideLine extends CustomClipper<Rect> {
  _BesideLine(Listenable presence, this.gone, this.isUp, this.isAhead)
    : super(reclip: presence);

  final ValueGetter<double> gone;
  final bool isUp;
  final bool isAhead;

  @override
  Rect getClip(Size size) {
    final way = gone() * size.height;
    // The line brings what is behind it.
    return isUp == isAhead
        ? Rect.fromLTRB(
            0,
            isUp ? size.height - way : way,
            size.width,
            size.height,
          )
        : Rect.fromLTRB(0, 0, size.width, isUp ? size.height - way : way);
  }

  @override
  bool shouldReclip(_BesideLine old) => true;
}

class _LinePainter extends CustomPainter {
  _LinePainter(Listenable presence, this.gone, this.isUp, this.color)
    : super(repaint: presence);

  final ValueGetter<double> gone;
  final bool isUp;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gone = this.gone();
    if (gone <= 0 || gone >= 1) return;
    final y = (isUp ? 1 - gone : gone) * size.height;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}

/// Shows [child] between brackets that open from the middle.
class CyberdeckBracketed extends StatelessWidget {
  /// [child], shown as far as [presence].
  const CyberdeckBracketed({
    super.key,
    required this.presence,
    this.from = 0,
    required this.color,
    required this.child,
  });

  /// How much is shown, from 0 to 1.
  final Animation<double> presence;

  /// The [presence] at which the brackets start.
  final double from;

  /// The colour of the brackets; null draws none.
  final Color? color;

  /// What appears or disappears.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brackets = _Brackets(presence, from, color);
    return CustomPaint(
      foregroundPainter: brackets,
      child: ClipRect(clipper: _BetweenBrackets(brackets), child: child),
    );
  }
}

class _Brackets extends CustomPainter {
  _Brackets(this.presence, this.from, this.color) : super(repaint: presence);

  final Animation<double> presence;
  final double from;
  final Color? color;

  double get open => ((presence.value - from) / (1 - from)).clamp(0.0, 1.0);

  Rect between(Size size) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.width * open,
    height: size.height,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final color = this.color;
    if (color == null || open <= 0 || open >= 1) return;
    paintCyberdeckBrackets(canvas, between(size).deflate(1), color);
  }

  @override
  bool shouldRepaint(_Brackets old) => true;
}

class _BetweenBrackets extends CustomClipper<Rect> {
  _BetweenBrackets(this.brackets) : super(reclip: brackets.presence);

  final _Brackets brackets;

  @override
  Rect getClip(Size size) => brackets.open >= 1
      ? (Offset.zero & size).inflate(24)
      : brackets.between(size);

  @override
  bool shouldReclip(_BetweenBrackets old) => true;
}
