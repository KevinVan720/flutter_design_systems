import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// An icon of Backlit: thin round lines in a 24 by 24 box.
///
/// ```dart
/// const compass = BacklitIconData(
///   'M20.5 12a8.5 8.5 0 1 1-17 0 8.5 8.5 0 1 1 17 0M15 9l-2 4-4 2 2-4z',
/// );
/// ```
///
/// {@category Icons}
@immutable
class BacklitIconData {
  /// The SVG path data [path], drawn as lines.
  const BacklitIconData(
    this.path, {
    this.directional = false,
    this.filled = false,
  });

  /// The SVG path data.
  final String path;

  /// Whether it points along the reading direction, and is mirrored from
  /// right to left.
  final bool directional;

  /// Whether what the lines enclose is filled.
  final bool filled;

  @override
  bool operator ==(Object other) =>
      other is BacklitIconData &&
      other.path == path &&
      other.directional == directional &&
      other.filled == filled;

  @override
  int get hashCode => Object.hash(path, directional, filled);
}

/// The icons Backlit draws its parts with, and those of an app's most
/// common actions.
///
/// {@category Icons}
abstract final class BacklitIcons {
  static const _ring = 'M20.5 12a8.5 8.5 0 1 1-17 0 8.5 8.5 0 1 1 17 0';

  /// A house.
  static const home = BacklitIconData(
    'M4 10.2 12 4l8 6.2V19a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 19zM9.5 20.5v-6h5v6',
  );

  /// A speech bubble.
  static const chat = BacklitIconData(
    'M20.5 15a2 2 0 0 1-2 2H8l-4.5 3.6V6a2 2 0 0 1 2-2h13a2 2 0 0 1 2 2z',
  );

  /// Two sliders.
  static const settings = BacklitIconData(
    'M20 7h-9.2M12 17H4M5.2 7H4M20 17h-1.2M10.8 7a2.8 2.8 0 1 1-5.6 0 2.8 2.8 0 1 1 5.6 0M18.8 17a2.8 2.8 0 1 1-5.6 0 2.8 2.8 0 1 1 5.6 0',
  );

  /// Four tiles.
  static const grid = BacklitIconData(
    'M6 4h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM20 7.5a3.5 3.5 0 1 1-7 0 3.5 3.5 0 1 1 7 0M11 16.5a3.5 3.5 0 1 1-7 0 3.5 3.5 0 1 1 7 0M15 13h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2h-3a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2z',
  );

  /// A plus.
  static const add = BacklitIconData('M12 5v14M5 12h14');

  /// A minus.
  static const remove = BacklitIconData('M5 12h14');

  /// A cross.
  static const close = BacklitIconData('m6.5 6.5 11 11M17.5 6.5l-11 11');

  /// A tick.
  static const check = BacklitIconData('M19 7 10 16.5 5 11.8');

  /// A filled square with round corners.
  static const stop = BacklitIconData(
    'M8.7 6.5h6.6a2.2 2.2 0 0 1 2.2 2.2v6.6a2.2 2.2 0 0 1-2.2 2.2H8.7a2.2 2.2 0 0 1-2.2-2.2V8.7a2.2 2.2 0 0 1 2.2-2.2z',
    filled: true,
  );

  /// A triangle that points on.
  static const play = BacklitIconData('M8 5.5v13l10.5-6.5z');

  /// Two bars: hold what plays.
  static const pause = BacklitIconData('M9 6v12M15 6v12');

  /// Two arrows that pass each other.
  static const swap = BacklitIconData(
    'M16 4.5 19.5 8 16 11.5M19.5 8H5M8 12.5 4.5 16 8 19.5M4.5 16H19',
  );

  /// A chevron down.
  static const chevronDown = BacklitIconData('m7 10 5 5 5-5');

  /// A chevron up.
  static const chevronUp = BacklitIconData('m7 14.5 5-5 5 5');

  /// A chevron toward the end of a line.
  static const chevronEnd = BacklitIconData('m10 7 5 5-5 5', directional: true);

  /// A chevron toward the start of a line.
  static const chevronStart = BacklitIconData(
    'm14.5 7-5 5 5 5',
    directional: true,
  );

  /// Two chevrons apart: a column that can be sorted.
  static const sortable = BacklitIconData('m8 9.5 4-4 4 4M8 14.5l4 4 4-4');

  /// An arrow back.
  static const back = BacklitIconData(
    'M19 12H5.5m5.8-6-6 6 6 6',
    directional: true,
  );

  /// An arrow on.
  static const forward = BacklitIconData(
    'M5 12h13.5m-5.8-6 6 6-6 6',
    directional: true,
  );

  /// An arrow up.
  static const arrowUp = BacklitIconData('M12 19V5.5m-6 5.8 6-6 6 6');

  /// An arrow down.
  static const arrowDown = BacklitIconData('M12 5v13.5m-6-5.8 6 6 6-6');

  /// A microphone.
  static const microphone = BacklitIconData(
    'M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5.5 11.5a6.5 6.5 0 0 0 13 0M12 18v3',
  );

  /// A stopwatch.
  static const timer = BacklitIconData(
    'M19.5 13a7.5 7.5 0 1 1-15 0 7.5 7.5 0 1 1 15 0M12 9.5V13l2.3 1.6M10 3h4',
  );

  /// A clock.
  static const clock = BacklitIconData('${_ring}M12 7.5V12l3 1.8');

  /// A calendar page.
  static const calendar = BacklitIconData(
    'M6 5h12a2 2 0 0 1 2 2v11.5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2zM8 3v3.5M16 3v3.5M4 10h16',
  );

  /// A magnifying glass.
  static const search = BacklitIconData(
    'M17 10.8a6.2 6.2 0 1 1-12.4 0 6.2 6.2 0 1 1 12.4 0M15.3 15.3 20 20',
  );

  /// Three dots in a row.
  static const more = BacklitIconData(
    'M4.8 12a.7.7 0 1 0 1.4 0a.7.7 0 1 0-1.4 0'
    'M11.3 12a.7.7 0 1 0 1.4 0a.7.7 0 1 0-1.4 0'
    'M17.8 12a.7.7 0 1 0 1.4 0a.7.7 0 1 0-1.4 0',
  );

  /// Three lines.
  static const menu = BacklitIconData('M4.5 7h15M4.5 12h15M4.5 17h15');

  /// An i in a ring.
  static const info = BacklitIconData('${_ring}M12 11.3v4.7M12 8h.01');

  /// A tick in a ring.
  static const success = BacklitIconData('${_ring}M8.3 12.2l2.6 2.6 4.8-5.4');

  /// An exclamation mark in a triangle.
  static const warning = BacklitIconData(
    'M10.5 4.8a1.75 1.75 0 0 1 3 0l7 12.4a1.75 1.75 0 0 1-1.5 2.6H5a1.75 1.75 0 0 1-1.5-2.6zM12 9.3v4.2M12 16.5h.01',
  );

  /// An exclamation mark in a ring.
  static const error = BacklitIconData('${_ring}M12 8v4.7M12 16h.01');

  /// A cross in a ring.
  static const clear = BacklitIconData(
    '${_ring}M9.3 9.3l5.4 5.4M14.7 9.3l-5.4 5.4',
  );

  /// An open eye.
  static const reveal = BacklitIconData(
    'M2.5 12Q6 5.8 12 5.8T21.5 12Q18 18.2 12 18.2T2.5 12zM14.9 12a2.9 2.9 0 1 1-5.8 0 2.9 2.9 0 1 1 5.8 0',
  );

  /// A struck-out eye.
  static const conceal = BacklitIconData(
    'M4 4l16 16M10.3 6Q11.2 5.8 12 5.8q6 0 9.5 6.2-1.1 1.9-2.5 3.3M6.5 7.6Q4.2 9 2.5 12 6 18.2 12 18.2q2.4 0 4.4-1M9.9 9.9a2.9 2.9 0 0 0 4.2 4.2',
  );

  /// A bell.
  static const bell = BacklitIconData(
    'M5 16.5h14q-1.7-1.9-1.7-6a5.3 5.3 0 0 0-10.6 0q0 4.1-1.7 6zM10 19.5q2 1.7 4 0',
  );

  /// A person.
  static const user = BacklitIconData(
    'M15.7 8a3.7 3.7 0 1 1-7.4 0 3.7 3.7 0 1 1 7.4 0M5 19.8q.7-5 7-5t7 5',
  );

  /// A folder.
  static const folder = BacklitIconData(
    'M3.5 7a2 2 0 0 1 2-2h3.6l2.2 2.5h7.2a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z',
  );

  /// Columns.
  static const chart = BacklitIconData('M5.5 19v-6M12 19V5M18.5 19v-9');

  /// A pen.
  static const edit = BacklitIconData(
    'M15.2 5.3l3.5 3.5M5 19l.9-4.2L16.3 4.4a1.7 1.7 0 0 1 2.4 0l.9.9a1.7 1.7 0 0 1 0 2.4L9.2 18.1z',
  );

  /// A bin.
  static const trash = BacklitIconData(
    'M4.5 6.5h15M9.5 6.5V4h5v2.5M6.5 6.5l.8 12a1.5 1.5 0 0 0 1.5 1.5h6.4a1.5 1.5 0 0 0 1.5-1.5l.8-12M10.3 10.5v5.5M13.7 10.5v5.5',
  );

  /// Two sheets.
  static const copy = BacklitIconData(
    'M10 8.5h8a1.5 1.5 0 0 1 1.5 1.5v8a1.5 1.5 0 0 1-1.5 1.5h-8A1.5 1.5 0 0 1 8.5 18v-8A1.5 1.5 0 0 1 10 8.5zM15.5 5.5a1 1 0 0 0-1-1H6A1.5 1.5 0 0 0 4.5 6v8.5a1 1 0 0 0 1 1',
  );

  /// An arrow out of a tray.
  static const upload = BacklitIconData(
    'M12 15V4.5M7.5 9 12 4.5 16.5 9M4.5 15v2.5a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V15',
  );

  /// Six dots: a row that can be moved.
  static const dragHandle = BacklitIconData(
    'M9 6.5h.01M15 6.5h.01M9 12h.01M15 12h.01M9 17.5h.01M15 17.5h.01',
  );

  /// Three quarters of a ring.
  static const busy = BacklitIconData('M20.5 12a8.5 8.5 0 1 1-8.5-8.5');

  /// A picture.
  static const picture = BacklitIconData(
    'M6 4.5h12a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-11a2 2 0 0 1 2-2z'
    'M10.5 9.5a1.5 1.5 0 1 1-3 0 1.5 1.5 0 1 1 3 0M4.5 17l4.5-4 3 2.5 3.5-3.5 4 4',
  );

  /// A star, for a rating.
  static const star = BacklitIconData(
    'm12 4 2.45 5 5.5.8-4 3.85.95 5.45L12 16.5l-4.9 2.6.95-5.45-4-3.85 5.5-.8z',
  );

  /// A pipette, to take a colour from the screen.
  static const pipette = BacklitIconData(
    'm13.5 6.5 4 4M15.5 4.5a2.1 2.1 0 0 1 3 0l1 1a2.1 2.1 0 0 1 0 3l-3 3-4-4z'
    'M12.8 8.7 5 16.5V19h2.5l7.8-7.8',
  );

  /// A paper clip, for a file with a message.
  static const attach = BacklitIconData(
    'm19 11.5-7.2 7.2a4.4 4.4 0 0 1-6.2-6.2l7.6-7.6a2.9 2.9 0 0 1 4.1 4.1'
    'l-7.5 7.5a1.4 1.4 0 0 1-2-2l6.9-6.9',
  );
}

/// The glyphs ui_core's parts draw in Backlit.
final RawGlyphs backlitGlyphs = RawGlyphs({
  for (final MapEntry(:key, :value) in const {
    RawGlyph.back: BacklitIcons.back,
    RawGlyph.forward: BacklitIcons.forward,
    RawGlyph.close: BacklitIcons.close,
    RawGlyph.menu: BacklitIcons.menu,
    RawGlyph.more: BacklitIcons.more,
    RawGlyph.expand: BacklitIcons.chevronDown,
    RawGlyph.collapse: BacklitIcons.chevronUp,
    RawGlyph.dropdown: BacklitIcons.chevronDown,
    RawGlyph.chevronStart: BacklitIcons.chevronStart,
    RawGlyph.chevronEnd: BacklitIcons.chevronEnd,
    RawGlyph.check: BacklitIcons.check,
    RawGlyph.indeterminate: BacklitIcons.remove,
    RawGlyph.search: BacklitIcons.search,
    RawGlyph.clear: BacklitIcons.clear,
    RawGlyph.calendar: BacklitIcons.calendar,
    RawGlyph.clock: BacklitIcons.clock,
    RawGlyph.reveal: BacklitIcons.reveal,
    RawGlyph.conceal: BacklitIcons.conceal,
    RawGlyph.sortAscending: BacklitIcons.arrowUp,
    RawGlyph.sortDescending: BacklitIcons.arrowDown,
    RawGlyph.sortable: BacklitIcons.sortable,
    RawGlyph.dragHandle: BacklitIcons.dragHandle,
    RawGlyph.add: BacklitIcons.add,
    RawGlyph.remove: BacklitIcons.remove,
    RawGlyph.upload: BacklitIcons.upload,
    RawGlyph.busy: BacklitIcons.busy,
    RawGlyph.info: BacklitIcons.info,
    RawGlyph.success: BacklitIcons.success,
    RawGlyph.warning: BacklitIcons.warning,
    RawGlyph.error: BacklitIcons.error,
  }.entries)
    // The set mirrors a directional role itself.
    key: (context) =>
        BacklitIcon(BacklitIconData(value.path, filled: value.filled)),
});

/// Draws a [BacklitIconData] in the [IconTheme]'s size and colour.
///
/// {@category Icons}
class BacklitIcon extends StatelessWidget {
  /// Draws [icon]; [semanticLabel] null leaves it out of the semantics tree.
  const BacklitIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.weight = 1.6,
    this.semanticLabel,
    this.applyTextScaling,
  });

  /// The icon.
  final BacklitIconData icon;

  /// Its size; the [IconTheme]'s when null.
  final double? size;

  /// Its colour; the [IconTheme]'s when null.
  final Color? color;

  /// How thick its lines are, in the 24 of its box.
  final double weight;

  /// What a screen reader hears.
  final String? semanticLabel;

  /// Whether it grows with the reader's text size; the [IconTheme]'s when
  /// null (in Backlit's own theme, it does).
  final bool? applyTextScaling;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = size ?? theme.size ?? 18;
    final s = (applyTextScaling ?? theme.applyTextScaling ?? false)
        ? MediaQuery.textScalerOf(context).scale(base)
        : base;
    Widget glyph = CustomPaint(
      size: Size.square(s),
      painter: _IconPainter(
        backlitIconPath(icon),
        color ?? theme.color ?? const Color(0xFF888888),
        weight,
        filled: icon.filled,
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

/// The lines of [icon], in a box 24 by 24. Not exported.
Path backlitIconPath(BacklitIconData icon) =>
    _paths[icon.path] ??= backlitSvgPath(icon.path);

class _IconPainter extends CustomPainter {
  const _IconPainter(this.path, this.color, this.weight, {this.filled = false});

  final Path path;
  final Color color;
  final double weight;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..scale(size.width / 24)
      ..drawPath(path, paint);
    if (filled) canvas.drawPath(path, paint..style = PaintingStyle.fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path ||
      old.color != color ||
      old.weight != weight ||
      old.filled != filled;
}

/// Parses SVG path data (all commands but none of the shorthands' errors).
@visibleForTesting
Path backlitSvgPath(String d) {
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
