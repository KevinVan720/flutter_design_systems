/// The arrow of fields and buttons that open a list.
library;

import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../surface.dart';
import 'corners.dart';
import '../theme.dart';

/// The arrow of a field or a button that opens a list; it turns over while the
/// list is open.
class GlossChevron extends StatelessWidget {
  /// An arrow in [color], turned over while [open].
  const GlossChevron({super.key, required this.open, required this.color});

  /// Whether the list is open.
  final bool open;

  /// Its text colour.
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 0.5 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
    curve: Curves.easeOutBack,
    builder: (context, turns, _) => Transform.rotate(
      angle: turns * 6.283185307179586,
      child: GlossTheme.of(context).glyphs.has(RawGlyph.dropdown)
          ? IconTheme.merge(
              data: IconThemeData(size: 12, color: color),
              child: GlossTheme.of(context).glyphs
                  .build(context, RawGlyph.dropdown),
            )
          : CustomPaint(
              size: const Size(10, 6),
              painter: _ChevronPainter(color),
            ),
    ),
  );
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0.5, 0.5)
        ..lineTo(size.width / 2, size.height - 0.5)
        ..lineTo(size.width - 0.5, 0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) => old.color != color;
}

/// The colour of an arrow on an off-white button.
Color glossBeadColor(GlossColors c) =>
    c.brightness == Brightness.dark ? c.text : c.textSecondary;

/// The options on their panel; the highlighted row stands 4 px inside it.

/// The round button with an arrow at the end of a select or a combobox, down
/// while [pressed] or [open].
class GlossDialBead extends StatelessWidget {
  /// A button [size] across.
  const GlossDialBead({
    super.key,
    required this.size,
    required this.enabled,
    required this.open,
    this.pressed = false,
  });

  /// Its width and height.
  final double size;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the list is open.
  final bool open;

  /// Whether its field is pressed.
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final corners = glossRoundEnds(theme);
    return SizedBox.square(
      dimension: size,
      child: AnimatedGlossSurface(
        decoration: enabled
            ? GlossSurfaceDecoration.pearl(c)
                  .copyWith(corners: corners, travel: pressed || open ? 1 : 0)
            : GlossSurfaceDecoration.pearl(c).copyWith(
                corners: corners,
                lens: 0,
                lift: 0,
                glow: const Color(0x00000000),
                foreground: c.textDisabled,
              ),
        child: Center(
          child: GlossChevron(
            open: open,
            color: enabled ? glossBeadColor(c) : c.textDisabled,
          ),
        ),
      ),
    );
  }
}
