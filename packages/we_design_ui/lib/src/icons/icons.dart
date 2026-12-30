import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icon_data.dart';

/// The glyphs ui_core's parts draw in WeUI. Not exported.
final RawGlyphs weGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in const {
    RawGlyph.back: WeIcons.back,
    RawGlyph.forward: WeIcons.forward,
    RawGlyph.close: WeIcons.close,
    RawGlyph.menu: WeIcons.menu,
    RawGlyph.more: WeIcons.more,
    RawGlyph.expand: WeIcons.chevronDown,
    RawGlyph.collapse: WeIcons.chevronUp,
    RawGlyph.dropdown: WeIcons.chevronDown,
    RawGlyph.chevronStart: WeIcons.chevronStart,
    RawGlyph.chevronEnd: WeIcons.arrow,
    RawGlyph.check: WeIcons.done,
    RawGlyph.indeterminate: WeIcons.remove,
    RawGlyph.search: WeIcons.search,
    RawGlyph.clear: WeIcons.close2Filled,
    RawGlyph.calendar: WeIcons.calendar,
    RawGlyph.clock: WeIcons.time,
    RawGlyph.reveal: WeIcons.eyesOn,
    RawGlyph.conceal: WeIcons.eyesOff,
    RawGlyph.sortAscending: WeIcons.arrowUp,
    RawGlyph.sortDescending: WeIcons.arrowDown,
    RawGlyph.sortable: WeIcons.sortable,
    RawGlyph.dragHandle: WeIcons.dragHandle,
    RawGlyph.add: WeIcons.add,
    RawGlyph.remove: WeIcons.remove,
    RawGlyph.upload: WeIcons.upload,
    RawGlyph.busy: WeIcons.time,
    RawGlyph.info: WeIcons.infoFilled,
    RawGlyph.success: WeIcons.done2Filled,
    RawGlyph.warning: WeIcons.errorFilled,
    RawGlyph.error: WeIcons.errorFilled,
  }.entries)
    // The set mirrors a directional role itself.
    key: (context) => WeIcon(
      value.isLines ? WeIconData.lines(value.path) : WeIconData(value.path),
    ),
});

/// Draws a [WeIconData] in the [IconTheme]'s size and colour.
///
/// {@category Icons}
class WeIcon extends StatelessWidget {
  /// Draws [icon]; [semanticLabel] null leaves it out of the semantics tree.
  const WeIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.applyTextScaling,
  });

  /// The icon.
  final WeIconData icon;

  /// Its size; the [IconTheme]'s when null.
  final double? size;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it grows with the reader's text size; the [IconTheme]'s when
  /// null (in WeUI's own theme, it does).
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = size ?? theme.size ?? 24;
    final s = (applyTextScaling ?? theme.applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context).scale(base)
        : base;
    Widget glyph = CustomPaint(
      size: Size.square(s),
      painter: _IconPainter(
        weIconPath(icon),
        color ?? theme.color ?? const Color(0xFF888888),
        isLines: icon.isLines,
      ),
    );
    if (icon.directional &&
        Directionality.maybeOf(context) == TextDirection.rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: SizedBox.square(dimension: s, child: glyph),
    );
  }
}

final Map<String, Path> _paths = <String, Path>{};

/// The path of [icon]. Not exported.
Path weIconPath(WeIconData icon) =>
    _paths[icon.path] ??= weSvgPath(icon.path)..fillType = PathFillType.evenOdd;

class _IconPainter extends CustomPainter {
  const _IconPainter(this.path, this.color, {required this.isLines});

  final Path path;
  final Color color;
  final bool isLines;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (isLines) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round;
    }
    canvas
      ..save()
      ..scale(size.width / 24)
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path || old.color != color || old.isLines != isLines;
}

/// Parses SVG path data (all commands but none of the shorthands' errors).
@visibleForTesting
Path weSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(
    r'[MmLlHhVvCcSsQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  var cx = 0.0, cy = 0.0; // the last control point
  var last = '';
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(tokens[i++]);
  // Arc flags may be written together ("a1 1 0 1 0 .001 0").
  double flag() {
    final t = tokens[i];
    if (t.length > 1 &&
        (t.startsWith('0') || t.startsWith('1')) &&
        !t.contains('.')) {
      tokens[i] = t.substring(1);
      return double.parse(t[0]);
    }
    i++;
    return double.parse(t);
  }

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0;
    final oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L';
        last = 'M';
        continue;
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
      case 'V':
        y = oy + n();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
      case 'S':
        final x1 = last == 'C' || last == 'S' ? 2 * x - cx : x;
        final y1 = last == 'C' || last == 'S' ? 2 * y - cy : y;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x2;
        cy = y2;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
      case 'T':
        final x1 = last == 'Q' || last == 'T' ? 2 * x - cx : x;
        final y1 = last == 'Q' || last == 'T' ? 2 * y - cy : y;
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(x1, y1, x, y);
        cx = x1;
        cy = y1;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag() != 0, sweep = flag() != 0;
        x = ox + n();
        y = oy + n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        // A close takes no numbers: one after it would never be consumed.
        if (i < tokens.length && !isCmd(tokens[i])) {
          throw FormatException('A number after a close', d);
        }
      default:
        throw FormatException('Not a path command: $cmd', d);
    }
    last = cmd.toUpperCase();
  }
  return path;
}
