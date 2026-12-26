/// How a thing comes and goes on the old desktop: at once, or in a few whole
/// steps. Nothing slides, nothing fades.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawMotion;

import '../pixels.dart';

/// The side of the blocks a piece dissolves in, and the step a size moves by.
const double retroDesktopBlock = 4;

/// The pace of a part that shows a change: [themed], where the theme gives its
/// parts one, else [own]. It runs evenly, and what is drawn moves in steps.
RawMotion retroDesktopPace(
  RawMotion themed, {
  Duration own = const Duration(milliseconds: 200),
}) => themed == RawMotion.none
    ? RawMotion.timed(duration: own, curve: Curves.linear)
    : themed;

/// [value], 0 to 1, in whole steps, [steps] of them.
double retroDesktopStepped(double value, int steps) =>
    (value.clamp(0.0, 1.0) * steps + 1e-6).floorToDouble() / steps;

// The order the sixteen blocks of a square go in.
const _order = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];

/// When the block at [x], [y] comes in a dissolve, 0 to 1.
double retroDesktopDissolveAt(int x, int y) => _order[y % 4 * 4 + x % 4] / 16;

/// [child] block by block: out in the first half of a change, in in the second,
/// so that one of two pieces is there at a time.
class RetroDesktopDissolve extends StatelessWidget {
  /// [child], there as far as [presence].
  const RetroDesktopDissolve({
    super.key,
    required this.presence,
    this.covered,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double>? covered;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: _InBlocks(presence, covered), child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Animation<double>>('presence', presence))
      ..add(ObjectFlagProperty<ValueGetter<double>?>.has('covered', covered));
  }
}

class _InBlocks extends CustomClipper<Path> {
  _InBlocks(this.presence, this.covered) : super(reclip: presence);

  final Animation<double> presence;
  final ValueGetter<double>? covered;

  @override
  Path getClip(Size size) {
    final there = math.min(presence.value, 1 - (covered?.call() ?? 0));
    final share = retroDesktopStepped(there * 2 - 1, 4);
    // Past the edges and the focus ring.
    final area = (Offset.zero & size).inflate(retroDesktopBlock * 3);
    final path = Path();
    if (share >= 1) return path..addRect(area);
    if (share <= 0) return path;
    final across = (area.width / retroDesktopBlock).ceil();
    final down = (area.height / retroDesktopBlock).ceil();
    for (var y = 0; y < down; y++) {
      for (var x = 0; x < across; x++) {
        if (retroDesktopDissolveAt(x, y) >= share) continue;
        path.addRect(
          Rect.fromLTWH(
            area.left + x * retroDesktopBlock,
            area.top + y * retroDesktopBlock,
            retroDesktopBlock,
            retroDesktopBlock,
          ),
        );
      }
    }
    return path;
  }

  @override
  bool shouldReclip(_InBlocks old) => true;
}

/// [child] after an outline has zoomed up to its size, as an opening window's
/// does.
class RetroDesktopZoom extends StatelessWidget {
  /// [child], there as far as [presence].
  const RetroDesktopZoom({
    super.key,
    required this.presence,
    this.from = 0,
    required this.color,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// The [presence] at which the outline starts.
  final double from;

  /// The outline's colour.
  final Color color;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) {
      final open = retroDesktopStepped((presence.value - from) / (1 - from), 4);
      return RetroDesktopPixelPaint(
        foreground: true,
        painter: _OutlinePainter(open, color),
        child: ClipRect(
          clipBehavior: open < 1 ? Clip.hardEdge : Clip.none,
          clipper: open < 1 ? const _Nothing() : null,
          child: child,
        ),
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Animation<double>>('presence', presence))
      ..add(DoubleProperty('from', from, defaultValue: 0.0))
      ..add(ColorProperty('color', color));
  }
}

class _Nothing extends CustomClipper<Rect> {
  const _Nothing();

  @override
  Rect getClip(Size size) => Rect.zero;

  @override
  bool shouldReclip(_Nothing old) => false;
}

class _OutlinePainter extends RetroDesktopPixelPainter {
  const _OutlinePainter(this.open, this.color);

  final double open;
  final Color color;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    if (open <= 0 || open >= 1) return;
    px.frame(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * open,
        height: size.height * open,
      ),
      color,
    );
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.open != open || old.color != color;
}

/// [child] turning over in its cell in whole steps, as a counter's digit does.
class RetroDesktopTurn extends StatelessWidget {
  /// [child], there as far as [presence].
  const RetroDesktopTurn({
    super.key,
    required this.presence,
    required this.isAhead,
    required this.covered,
    required this.isUp,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// Whether it is the one that comes.
  final bool isAhead;

  /// How far a newer piece has come over it, 0 to 1.
  final ValueGetter<double> covered;

  /// Whether the cell turns up.
  final bool isUp;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: presence,
      builder: (context, child) {
        final there = presence.value.clamp(0.0, 1.0);
        final way = isAhead
            ? 1 - retroDesktopStepped(there, 4)
            : -retroDesktopStepped(math.max(1 - there, covered()), 4);
        return FractionalTranslation(
          translation: Offset(0, isUp ? way : -way),
          child: child,
        );
      },
      child: child,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Animation<double>>('presence', presence))
      ..add(
        FlagProperty(
          'isAhead',
          value: isAhead,
          ifTrue: 'coming',
          ifFalse: 'going',
        ),
      )
      ..add(ObjectFlagProperty<ValueGetter<double>>.has('covered', covered))
      ..add(FlagProperty('isUp', value: isUp, ifTrue: 'up', ifFalse: 'down'));
  }
}
