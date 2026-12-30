// The lacquer plate every pressable part stands on: an edge, a fill (plain
// lacquer or brass), the hover and press layers, the inlaid line and the
// focus lines, painted in the part's own outline.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'border.dart';
import 'paint.dart';

/// What to draw for the surface of a small component.
@immutable
class LacquerPlate {
  /// A surface of [shape].
  const LacquerPlate({
    required this.shape,
    required this.colors,
    this.fill,
    this.brass = 0,
    this.edge = const Color(0x00000000),
    this.side,
    this.stroke = 1,
    this.inlay = const Color(0x00000000),
    this.inlayInset = 3,
    this.overlay = const Color(0x00000000),
    this.lines = const Color(0x00000000),
    this.linesT = 0,
    this.linesInset = 8,
    this.trim,
    this.trimColor = const Color(0x00000000),
    this.trimShape = LacquerTrimShape.filet,
    this.flush = false,
  });

  /// The outline.
  final ShapeBorder shape;

  /// The colours of the theme, for the metal.
  final LacquerColors colors;

  /// The background colour; null has none.
  final Color? fill;

  /// How much of the metal background shows, from 0 to 1.
  final double brass;

  /// Whether the metal is flat, without a light top and a dark bottom.
  final bool flush;

  /// The colour of the border.
  final Color edge;

  /// The border from a style, in place of [edge] and [stroke]. One without a
  /// width draws none; null uses [edge].
  final BorderSide? side;

  /// The width of the border and of the line inside it.
  final double stroke;

  /// The colour of the line inside the border.
  final Color inlay;

  /// The distance from the edge to that line, as in
  /// [LacquerMetrics.inlayInset].
  final double inlayInset;

  /// The colour over the background, for the pointer and a press.
  final Color overlay;

  /// The colour of the focus lines.
  final Color lines;

  /// How much of the focus lines shows, from 0 to 1.
  final double linesT;

  /// How far the focus lines are from the two ends.
  final double linesInset;

  /// The details on the border; null has none.
  final LacquerTrim? trim;

  /// The colour of the trim.
  final Color trimColor;

  /// The shape of the trim.
  final LacquerTrimShape trimShape;
}

/// Draws a [LacquerPlate] behind its child.
class LacquerPlatePainter extends CustomPainter {
  /// A painter for [plate].
  const LacquerPlatePainter(this.plate, this.direction);

  /// What to draw.
  final LacquerPlate plate;

  /// The reading direction.
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final p = plate;
    final rect = Offset.zero & size;
    final outer = p.shape.getOuterPath(rect, textDirection: direction);
    final side = p.side;
    final rim = side == null
        ? p.edge
        : side.style == BorderStyle.none || side.width <= 0
        ? const Color(0x00000000)
        : side.color;
    final rimWidth = side?.width ?? p.stroke;
    final hasEdge = rim.a > 0;
    final inner = hasEdge ? _inside(p.shape, rect, rimWidth) : outer;
    // The rim under an opaque face; round a see-through one, a ring alone.
    final covered = (p.fill?.a ?? 0) >= 1 || p.brass > 0;
    if (hasEdge) {
      canvas.drawPath(
        covered
            ? outer
            // A ring as one even-odd path: a Path.combine difference comes
            // back without its hole on the web.
            : (Path()
                ..fillType = PathFillType.evenOdd
                ..addPath(outer, Offset.zero)
                ..addPath(inner, Offset.zero)),
        Paint()..color = rim,
      );
    }
    if (p.fill case final fill? when fill.a > 0) {
      canvas.drawPath(inner, Paint()..color = fill);
    }
    if (p.brass > 0 && p.flush) {
      // Inlaid flush: the lacquer shows between the hairline and the field.
      canvas.drawPath(inner, Paint()..color = p.colors.background);
      final field = _inside(p.shape, rect, rimWidth + 2 * p.stroke);
      final bounds = field.getBounds();
      canvas.drawPath(
        field,
        Paint()
          ..shader = RawLinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.colors.metal,
              Color.lerp(p.colors.metal, p.colors.metalLight, 0.35)!,
              p.colors.metal,
            ],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(bounds)
          ..color = Color.fromRGBO(0, 0, 0, p.brass),
      );
    } else if (p.brass > 0) {
      lacquerPaintBrass(canvas, inner, p.colors, t: p.brass);
    }
    if (p.overlay.a > 0) canvas.drawPath(inner, Paint()..color = p.overlay);
    // Round corners (a rounded rectangle, a stadium) take the hardware,
    // following each corner; any other outline its inlaid line alone.
    final rectLike = switch (p.shape) {
      RoundedRectangleBorder() || StadiumBorder() => true,
      final RawCornerBorder b =>
        b.style == RawCornerStyle.round && b.styles == null,
      _ => false,
    };
    if (p.trim case final trim? when !rectLike && trim.filet) {
      // The hardware sits on a rectangle's corners: any other outline takes
      // its inlaid line alone, along the outline.
      canvas.drawPath(
        _inside(p.shape, rect, p.inlayInset + p.stroke / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = p.stroke
          ..color = p.trimColor,
      );
    } else if (p.trim case final trim?) {
      lacquerPaintTrim(
        canvas,
        rect,
        trim,
        p.trimColor,
        shape: p.trimShape,
        outline: p.shape,
        direction: direction,
        stroke: p.stroke,
      );
    } else if (p.inlay.a > 0) {
      canvas.drawPath(
        _inside(p.shape, rect, p.inlayInset + p.stroke / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = p.stroke
          ..color = p.inlay,
      );
    }
    lacquerPaintEndLines(
      canvas,
      rect,
      p.lines,
      p.linesT,
      inset: p.linesInset,
      stroke: p.stroke * 1.5,
    );
  }

  Path _inside(ShapeBorder shape, Rect rect, double by) {
    // A line in a cut corner runs beside the cut, [by] from it all along.
    if (shape is BeveledRectangleBorder) {
      return RawCornerBorder.maybeFrom(shape)!
          .inset(EdgeInsets.all(by))
          .getOuterPath(rect.deflate(by), textDirection: direction);
    }
    if (shape is OutlinedBorder) {
      return shape
          .copyWith(side: BorderSide(width: by))
          .getInnerPath(rect, textDirection: direction);
    }
    return shape.getOuterPath(rect.deflate(by), textDirection: direction);
  }

  @override
  bool shouldRepaint(LacquerPlatePainter old) =>
      old.direction != direction ||
      old.plate.shape != plate.shape ||
      old.plate.colors != plate.colors ||
      old.plate.fill != plate.fill ||
      old.plate.brass != plate.brass ||
      old.plate.flush != plate.flush ||
      old.plate.edge != plate.edge ||
      old.plate.side != plate.side ||
      old.plate.stroke != plate.stroke ||
      old.plate.inlay != plate.inlay ||
      old.plate.overlay != plate.overlay ||
      old.plate.lines != plate.lines ||
      old.plate.linesT != plate.linesT ||
      old.plate.linesInset != plate.linesInset ||
      old.plate.trim != plate.trim ||
      old.plate.trimColor != plate.trimColor ||
      old.plate.trimShape != plate.trimShape;
}

/// The colour over a background for the pointer and a press, on a component
/// whose text has the colour [foreground].
///
/// With [metal], a press shines in that colour, or gets darker where [brass] is
/// 1. [polish] is the strength of a full press, and [sheen] is
/// [LacquerOrnament.polish].
Color lacquerPlateOverlay(
  LacquerStateLike v,
  Color foreground, {
  Color? metal,
  double brass = 0,
  double? polish,
  double sheen = 1,
  Color? fill,
}) {
  const black = Color(0xFF000000);
  final lift = foreground.withValues(alpha: 0.08 * v.hover * (1 - v.press));
  // Without brass a press lifts toward light words only on a near-black fill
  // (where a sink would not show); on any other fill it sinks, so the words
  // keep their contrast.
  final shade =
      foreground.computeLuminance() > 0.4 &&
          (fill == null || fill.computeLuminance() < 0.03)
      ? foreground
      : black;
  final toward = metal == null || polish != null || sheen >= 1
      ? metal
      : Color.lerp(shade, metal, sheen)!;
  final tone = toward == null ? black : Color.lerp(toward, black, brass)!;
  final reach =
      (polish ?? (metal == null ? 0.2 : 0.22)) *
      (metal != null && brass == 0 && sheen > 1 ? sheen : 1);
  final sink = tone.withValues(alpha: math.min(1, reach * v.press));
  return Color.alphaBlend(sink, lift);
}

/// How far the pointer and a press show.
abstract interface class LacquerStateLike {
  /// For the pointer over the component, from 0 to 1.
  double get hover;

  /// For a press, from 0 to 1.
  double get press;
}

/// [child] in capitals when it is a [Text] of a string; a screen reader still
/// gets the original text. Another widget stays as it is, but a `LacquerSwap`
/// in it writes capitals too.
///
/// The capitals are those of the language of the text or the app.
Widget lacquerCaps(Widget child) {
  if (child is Text && child.data != null) {
    final words = child.data!;
    return Builder(
      key: child.key,
      builder: (context) => Text(
        upperCaseFor(
          words,
          child.locale ?? Localizations.maybeLocaleOf(context),
        ),
        semanticsLabel: child.semanticsLabel ?? words,
        style: child.style,
        textAlign: child.textAlign,
        maxLines: child.maxLines,
        overflow: child.overflow,
        softWrap: child.softWrap,
      ),
    );
  }
  return LacquerCapsScope(child: child);
}

/// Tells a component in it that its text is written in capitals.
class LacquerCapsScope extends InheritedWidget {
  /// [child], with its text in capitals.
  const LacquerCapsScope({super.key, required super.child});

  /// [piece] in capitals when [context] is in a [LacquerCapsScope].
  static Widget piece(BuildContext context, Widget piece) =>
      context.dependOnInheritedWidgetOfExactType<LacquerCapsScope>() == null
      ? piece
      : lacquerCaps(piece);

  @override
  bool updateShouldNotify(LacquerCapsScope old) => false;
}

/// [child] in [style], and in capitals when [caps] and it is a [Text].
///
/// The other settings are for a [Text] that has none of its own, as in
/// [DefaultTextStyle.merge].
Widget lacquerText(
  Widget child, {
  required TextStyle style,
  bool caps = false,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => DefaultTextStyle.merge(
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  child: caps ? lacquerCaps(child) : child,
);

/// The text of [slot] when it is a [Text], or null.
String? lacquerTextOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;
