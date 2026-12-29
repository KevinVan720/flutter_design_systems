import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A key's state from a part's widget states.
PixelKeyState pixelKeyState(Set<WidgetState> states, {bool latched = false}) {
  if (states.contains(WidgetState.disabled)) return PixelKeyState.disabled;
  if (states.contains(WidgetState.pressed)) return PixelKeyState.pressed;
  if (latched || states.contains(WidgetState.selected)) {
    return PixelKeyState.latched;
  }
  if (states.contains(WidgetState.hovered)) return PixelKeyState.hover;
  return PixelKeyState.rest;
}

/// A pressable part's cursor: the click hand, the arrow when off, unless a
/// layer of [layers] gives its own for the states.
WidgetStateMouseCursor pixelPressCursor(List<PixelStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) => PixelStyleOf(layers, states).cursor(
        states.contains(WidgetState.disabled)
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
      ),
    );

/// [steps] (start, top, end, bottom, in art pixels) as left, top, right and
/// bottom for [direction].
PixelInsets pixelInsetsFor(
  TextDirection direction,
  int start,
  int top,
  int end,
  int bottom,
) => direction == TextDirection.rtl
    ? (left: end, top: top, right: start, bottom: bottom)
    : (left: start, top: top, right: end, bottom: bottom);

/// A control's [room] at the theme's density: a pixel more or less above and
/// below for each step down, and on either side for each step across.
PixelInsets pixelRoom(PixelThemeData theme, PixelInsets room) {
  final x = theme.density.horizontal.round();
  final y = theme.density.vertical.round();
  if (x == 0 && y == 0) return room;
  return (
    left: math.max(0, room.left + x),
    top: math.max(0, room.top + y),
    right: math.max(0, room.right + x),
    bottom: math.max(0, room.bottom + y),
  );
}

/// A control's least height [art] at the theme's density.
int pixelLeast(PixelThemeData theme, int art) =>
    math.max(0, art + 2 * theme.density.vertical.round());

/// A key's face over its band, in art pixels, with words in [style] (the
/// theme's label when null) in it.
int pixelKeyFace(
  BuildContext context,
  PixelThemeData theme, [
  TextStyle? style,
]) => pixelLeast(
  theme,
  math.max(18, pixelLineArt(context, style ?? theme.textTheme.label) + 6),
);

/// A part's words: [child] set in [style] and [color] in device pixels, on
/// one line unless [maxLines] says otherwise.
///
/// Only words (a [Text] or a [RichText]) go in a [PixelDeviceBox]. Any other
/// child (a dialog's form: radios, a button) is laid out as it is, with
/// [style] and [color] for the words it has: measured in device pixels, its
/// gaps would shrink and its parts' own labels would show at a fraction of
/// their size.
Widget pixelLabel(
  Widget child, {
  required TextStyle style,
  required Color color,
  int? maxLines = 1,
  AlignmentGeometry alignment = AlignmentDirectional.centerStart,
}) {
  final words = DefaultTextStyle.merge(
    style: style.copyWith(color: color),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    child: child,
  );
  return child is Text || child is RichText
      ? PixelDeviceBox(alignment: alignment, style: style, child: words)
      : Align(
          alignment: alignment,
          widthFactor: 1,
          heightFactor: 1,
          child: words,
        );
}

/// [child] level with the first line of words in [style] beside it: at
/// least one line tall, [child] centred in it, so a glyph or a box next to
/// words that wrap stays with their first line.
Widget pixelFirstLine(BuildContext context, TextStyle style, Widget child) {
  final height = PixelGrid.of(context).art(pixelLineArt(context, style));
  return ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: Align(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// A gap of [n] art pixels across.
class PixelGapX extends StatelessWidget {
  /// [n] art pixels.
  const PixelGapX(this.n, {super.key});

  /// The art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: PixelGrid.of(context).art(n));
}

/// A gap of [n] art pixels down.
class PixelGapY extends StatelessWidget {
  /// [n] art pixels.
  const PixelGapY(this.n, {super.key});

  /// The art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: PixelGrid.of(context).art(n));
}

/// What an avatar whose disc is [disc] shows of its [initials] in [style], and
/// how wide that is: letters that would touch the disc's edge show as one. It
/// goes by the widest pair, so that all discs of one size have as many letters,
/// a narrow IP as a wide MR. [count]: a figure after a row of avatars, which
/// goes by itself.
(String, double) pixelAvatarLetters(
  PixelGrid grid,
  int disc,
  String initials,
  TextStyle style, {
  bool count = false,
}) {
  double widthOf(String s) {
    final painter = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  if (initials.isEmpty) return ('', 0);
  final width = widthOf(initials);
  final widest = count || initials.characters.length < 2
      ? width
      : math.max(width, widthOf('MM'));
  // At the letters' height the disc's stepped edge stands 2 pixels in.
  if (grid.ceil(widest) + 4 <= disc) return (initials, width);
  final first = initials.characters.first;
  return (first, widthOf(first));
}

/// The disc of an avatar of [size], and of the count after a row of them:
/// one size for one [size], whatever the letters. Up to 20 it is twice as
/// wide as its type, so it grows as [style], the letters', does at a reader's
/// text size; a bigger one has the room for them.
int pixelAvatarDisc(PixelGrid grid, int size, TextStyle style) {
  final type = grid.ceil(style.fontSize ?? 20);
  final disc = math.max(size, (math.min(size, 20) * type / 10).round());
  return disc.isOdd == size.isOdd ? disc : disc + 1;
}

/// The height of one line of [style], in whole art pixels.
int pixelLineArt(BuildContext context, TextStyle style) {
  final line = TextPainter(
    text: TextSpan(text: 'X', style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final height = PixelGrid.of(context).ceilExtent(line.height);
  line.dispose();
  return PixelGrid.of(context).floor(height);
}

/// The ink a part's fill sets for what stands on it: a chosen row's fill
/// gives its own words' colour, so a flat key at rest on it (a glyph alone,
/// no plate) reads on the fill as the words do. Not exported.
class PixelOnFill extends InheritedWidget {
  /// Gives [ink] to the flat keys in [child].
  const PixelOnFill({super.key, required this.ink, required super.child});

  /// The words' colour on the fill.
  final Color ink;

  /// The ink of the fill [context] stands on, or null on none.
  static Color? inkOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PixelOnFill>()?.ink;

  @override
  bool updateShouldNotify(PixelOnFill old) => ink != old.ink;
}
