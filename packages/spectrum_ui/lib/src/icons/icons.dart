import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icon_data.dart';
import 'illustration_data.dart';
import 'marks.dart';

export 'icon_data.dart';
export 'illustration_data.dart';

/// The glyphs ui_core's parts draw in Spectrum.
final RawGlyphs spectrumGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in const {
    RawGlyph.back: SpectrumIcons.chevronLeft,
    RawGlyph.forward: SpectrumIcons.chevronRight,
    RawGlyph.close: SpectrumIcons.close,
    RawGlyph.menu: SpectrumIcons.menuHamburger,
    RawGlyph.more: SpectrumIcons.more,
    RawGlyph.expand: SpectrumIcons.chevronDown,
    RawGlyph.collapse: SpectrumIcons.chevronUp,
    RawGlyph.dropdown: SpectrumIcons.chevronDown,
    RawGlyph.chevronStart: SpectrumIcons.chevronLeft,
    RawGlyph.chevronEnd: SpectrumIcons.chevronRight,
    RawGlyph.check: SpectrumIcons.checkmark,
    RawGlyph.indeterminate: SpectrumIconData(
      'M4 9.25h12a.75.75 0 0 1 0 1.5h-12a.75.75 0 0 1 0-1.5Z',
    ),
    RawGlyph.search: SpectrumIcons.search,
    RawGlyph.clear: SpectrumIcons.closeCircle,
    RawGlyph.calendar: SpectrumIcons.calendar,
    RawGlyph.clock: SpectrumIcons.clock,
    RawGlyph.reveal: SpectrumIcons.visibility,
    RawGlyph.conceal: SpectrumIcons.visibilityOff,
    RawGlyph.sortAscending: SpectrumIcons.sortUp,
    RawGlyph.sortDescending: SpectrumIcons.sortDown,
    RawGlyph.sortable: SpectrumIcons.sort,
    RawGlyph.dragHandle: SpectrumIcons.move,
    RawGlyph.add: SpectrumIcons.add,
    RawGlyph.remove: SpectrumIconData(
      'M4 9.25h12a.75.75 0 0 1 0 1.5h-12a.75.75 0 0 1 0-1.5Z',
    ),
    RawGlyph.upload: SpectrumIcons.upload,
    RawGlyph.busy: SpectrumIcons.refresh,
    RawGlyph.info: SpectrumIcons.infoCircle,
    RawGlyph.success: SpectrumIcons.checkmarkCircle,
    RawGlyph.warning: SpectrumIcons.alertTriangle,
    RawGlyph.error: SpectrumIcons.alertTriangle,
  }.entries)
    // The set mirrors a directional role itself.
    key: (context) => SpectrumIcon(SpectrumIconData(value.path)),
});

/// Draws a [SpectrumIconData] in the [IconTheme]'s size and colour.
///
/// ```dart
/// const SpectrumIcon(SpectrumIcons.folder)
/// ```
///
/// {@category Icons}
class SpectrumIcon extends StatelessWidget {
  /// Draws [icon]; [semanticLabel] null leaves it out of the semantics tree.
  const SpectrumIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.applyTextScaling,
  });

  /// The icon.
  final SpectrumIconData icon;

  /// Its size; the [IconTheme]'s when null.
  final double? size;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it grows with the reader's text size; the [IconTheme]'s when
  /// null (in Spectrum's own theme, it does).
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    excludeSemantics: semanticLabel == null,
    child: _Shape(
      path: spectrumIconPath(icon.path),
      box: 20,
      size: size,
      color: color,
      directional: icon.directional,
      applyTextScaling: applyTextScaling,
    ),
  );
}

/// Draws a [SpectrumIllustrationData] in the [IconTheme]'s colour: over the
/// words of an empty page, in a box to drop files on.
///
/// ```dart
/// const SpectrumIllustration(SpectrumIllustrations.noSearchResults)
/// ```
///
/// {@category Icons}
class SpectrumIllustration extends StatelessWidget {
  /// Draws [illustration] [size] wide.
  const SpectrumIllustration(
    this.illustration, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The picture.
  final SpectrumIllustrationData illustration;

  /// How wide it is; the [IconTheme]'s size when null. Under 72 it takes the
  /// drawing for a small place.
  final double? size;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// What a screen reader hears; nothing when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final width = size ?? IconTheme.of(context).size ?? 96;
    final isSmall = width < 72;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: semanticLabel == null,
      child: _Shape(
        path: spectrumIconPath(
          isSmall ? illustration.small : illustration.medium,
        )..fillType = PathFillType.evenOdd,
        box: isSmall ? 48 : 96,
        size: width,
        color: color,
        directional: false,
        applyTextScaling: false,
      ),
    );
  }
}

/// Draws one of the small [mark]s of a control, a quarter larger at a finger's
/// scale. Not exported.
class SpectrumMark extends StatelessWidget {
  /// Draws [mark] [width] wide.
  const SpectrumMark(
    this.mark, {
    super.key,
    required this.width,
    this.color,
    this.directional = false,
  });

  /// The mark.
  final SpectrumMarkData mark;

  /// How wide it is.
  final double width;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// Whether it is mirrored from right to left.
  final bool directional;

  @override
  Widget build(BuildContext context) => _Shape(
    path: spectrumIconPath(mark.path),
    box: mark.width,
    size: width,
    color: color,
    directional: directional,
    applyTextScaling: null,
  );
}

class _Shape extends StatelessWidget {
  const _Shape({
    required this.path,
    required this.box,
    required this.size,
    required this.color,
    required this.directional,
    required this.applyTextScaling,
  });

  final Path path;
  final double box;
  final double? size;
  final Color? color;
  final bool directional;
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = size ?? theme.size ?? 20;
    final s = (applyTextScaling ?? theme.applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context).scale(base)
        : base;
    Widget glyph = CustomPaint(
      size: Size.square(s),
      painter: _ShapePainter(path, box, color ?? theme.color!),
    );
    if (directional && Directionality.maybeOf(context) == TextDirection.rtl) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    return SizedBox.square(dimension: s, child: glyph);
  }
}

final Map<String, Path> _paths = <String, Path>{};

/// The shape of the path data [d]. Not exported.
Path spectrumIconPath(String d) => _paths[d] ??= spectrumSvgPath(d);

class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.path, this.box, this.color);

  final Path path;
  final double box;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / box)
      ..drawPath(path, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.path != path || old.box != box || old.color != color;
}

/// Parses SVG path data (all commands but none of the shorthands' errors).
@visibleForTesting
Path spectrumSvgPath(String d) {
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
