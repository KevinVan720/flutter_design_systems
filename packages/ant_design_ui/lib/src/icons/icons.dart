import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icon_data.dart';

export 'icon_data.dart';

/// The glyphs ui_core's parts draw in Ant Design.
final RawGlyphs antGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in const {
    RawGlyph.back: AntIcons.leftOutlined,
    RawGlyph.forward: AntIcons.rightOutlined,
    RawGlyph.close: AntIcons.closeOutlined,
    RawGlyph.menu: AntIcons.menuOutlined,
    RawGlyph.more: AntIcons.ellipsisOutlined,
    RawGlyph.expand: AntIcons.downOutlined,
    RawGlyph.collapse: AntIcons.upOutlined,
    RawGlyph.dropdown: AntIcons.downOutlined,
    RawGlyph.chevronStart: AntIcons.leftOutlined,
    RawGlyph.chevronEnd: AntIcons.rightOutlined,
    RawGlyph.check: AntIcons.checkOutlined,
    RawGlyph.indeterminate: AntIcons.minusOutlined,
    RawGlyph.search: AntIcons.searchOutlined,
    RawGlyph.clear: AntIcons.closeCircleFilled,
    RawGlyph.calendar: AntIcons.calendarOutlined,
    RawGlyph.clock: AntIcons.clockCircleOutlined,
    RawGlyph.reveal: AntIcons.eyeOutlined,
    RawGlyph.conceal: AntIcons.eyeInvisibleOutlined,
    RawGlyph.sortAscending: AntIcons.caretUpFilled,
    RawGlyph.sortDescending: AntIcons.caretDownFilled,
    RawGlyph.sortable: AntIcons.columnHeightOutlined,
    RawGlyph.dragHandle: AntIcons.holderOutlined,
    RawGlyph.add: AntIcons.plusOutlined,
    RawGlyph.remove: AntIcons.minusOutlined,
    RawGlyph.upload: AntIcons.uploadOutlined,
    RawGlyph.busy: AntIcons.loadingOutlined,
    RawGlyph.info: AntIcons.infoCircleFilled,
    RawGlyph.success: AntIcons.checkCircleFilled,
    RawGlyph.warning: AntIcons.exclamationCircleFilled,
    RawGlyph.error: AntIcons.closeCircleFilled,
  }.entries)
    // The set mirrors a directional role itself.
    key: (context) => AntIcon(
      AntIconData(value.path, box: value.box, evenOdd: value.evenOdd),
    ),
});

/// Draws a [AntIconData] in the [IconTheme]'s size and colour.
///
/// ```dart
/// const AntIcon(AntIcons.folderOutlined)
/// ```
///
/// {@category Icons}
class AntIcon extends StatelessWidget {
  /// Draws [icon]; [semanticLabel] null leaves it out of the semantics tree.
  const AntIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.applyTextScaling,
  });

  /// The icon.
  final AntIconData icon;

  /// Its size; the [IconTheme]'s when null.
  final double? size;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// What a screen reader hears.
  final String? semanticLabel;

  /// Whether it grows with the reader's text size; the [IconTheme]'s when
  /// null (in Ant Design's own theme, it does).
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    excludeSemantics: semanticLabel == null,
    child: _Shape(
      icon: icon,
      size: size,
      color: color,
      applyTextScaling: applyTextScaling,
    ),
  );
}

class _Shape extends StatelessWidget {
  const _Shape({
    required this.icon,
    required this.size,
    required this.color,
    required this.applyTextScaling,
  });

  final AntIconData icon;
  final double? size;
  final Color? color;
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = size ?? theme.size ?? 14;
    final s = (applyTextScaling ?? theme.applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context).scale(base)
        : base;
    Widget glyph = CustomPaint(
      size: Size.square(s),
      painter: _ShapePainter(icon, color ?? theme.color!),
    );
    if (icon.directional &&
        Directionality.maybeOf(context) == TextDirection.rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return SizedBox.square(dimension: s, child: glyph);
  }
}

final Map<String, Path> _paths = <String, Path>{};

Path _pathOf(AntIconData icon) =>
    _paths[icon.path] ??= antSvgPath(icon.path)
      ..fillType = icon.evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;

class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.icon, this.color);

  final AntIconData icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final box = icon.box;
    canvas
      ..save()
      ..scale(size.width / box.width)
      ..translate(-box.left, -box.top)
      ..drawPath(_pathOf(icon), Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.icon != icon || old.color != color;
}

/// Parses SVG path data (all commands but none of the shorthands' errors).
@visibleForTesting
Path antSvgPath(String d) {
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
