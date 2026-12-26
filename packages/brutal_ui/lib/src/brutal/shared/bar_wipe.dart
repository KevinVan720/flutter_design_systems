/// A heavy bar that runs across a piece and leaves another behind it: how
/// Brutal changes one thing for another in place.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// [child] as far as the bar has come, from where reading starts. What the bar
/// brings stands behind it, what it runs over still stands ahead of it.
class BrutalBarWipe extends StatelessWidget {
  /// [child], there as far as [presence].
  const BrutalBarWipe({
    super.key,
    required this.presence,
    this.isAhead = true,
    this.covered,
    this.room,
    this.alignment = Alignment.center,
    required this.child,
  });

  /// How far it is there, 0 to 1.
  final Animation<double> presence;

  /// Whether the bar brings it, else it runs over it.
  final bool isAhead;

  /// How far a newer piece has come over this one, 0 to 1.
  final ValueGetter<double>? covered;

  /// The room the bar runs across; null: the child's own.
  final ValueGetter<Size>? room;

  /// Where the child stands in that room.
  final AlignmentGeometry alignment;

  /// What comes or goes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final rule = theme.borderWidth > 0
        ? theme.borderWidth
        : BrutalMetrics.borderWidth;
    final direction = Directionality.of(context);
    final run = _Run(
      presence: presence,
      isAhead: isAhead,
      covered: covered,
      room: room,
      alignment: alignment.resolve(direction),
      rtl: direction == TextDirection.rtl,
      bar: rule * 4,
    );
    return CustomPaint(
      foregroundPainter: isAhead
          ? _BarPainter(
              run,
              DefaultTextStyle.of(context).style.color ??
                  theme.colors.foreground,
            )
          : null,
      child: ClipRect(clipper: _BesideBar(run), child: child),
    );
  }
}

// Where the bar is.
class _Run {
  const _Run({
    required this.presence,
    required this.isAhead,
    required this.covered,
    required this.room,
    required this.alignment,
    required this.rtl,
    required this.bar,
  });

  final Animation<double> presence;
  final bool isAhead;
  final ValueGetter<double>? covered;
  final ValueGetter<Size>? room;
  final Alignment alignment;
  final bool rtl;
  final double bar;

  double get _gone {
    final there = presence.value.clamp(0.0, 1.0);
    return isAhead ? there : math.max(1 - there, covered?.call() ?? 0);
  }

  // The bar across a piece of [size], and the room it runs through.
  ({Rect bar, Rect room}) across(Size size) {
    final wide = room?.call() ?? size;
    final area = alignment.alongOffset(size - wide as Offset) & wide;
    final front = _gone * (area.width + bar);
    final left = rtl ? area.right - front : area.left + front - bar;
    return (bar: Rect.fromLTWH(left, area.top, bar, area.height), room: area);
  }

  bool get isRunning => _gone > 0 && _gone < 1;
}

class _BesideBar extends CustomClipper<Rect> {
  _BesideBar(this.run) : super(reclip: run.presence);

  final _Run run;

  // Past any shadow.
  static const double _beyond = 1e4;

  @override
  Rect getClip(Size size) {
    final all = (Offset.zero & size).inflate(_beyond);
    final gone = run._gone;
    if (gone >= 1) return run.isAhead ? all : Rect.zero;
    if (gone <= 0) return run.isAhead ? Rect.zero : all;
    final bar = run.across(size).bar;
    // What it brings is behind it, where reading starts.
    return run.isAhead != run.rtl
        ? Rect.fromLTRB(all.left, all.top, bar.left, all.bottom)
        : Rect.fromLTRB(bar.right, all.top, all.right, all.bottom);
  }

  @override
  bool shouldReclip(_BesideBar old) => true;
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.run, this.color) : super(repaint: run.presence);

  final _Run run;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (!run.isRunning) return;
    final (:bar, :room) = run.across(size);
    canvas.drawRect(bar.intersect(room), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BarPainter old) => true;
}
