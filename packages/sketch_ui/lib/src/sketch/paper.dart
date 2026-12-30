/// Sketch's paper: what is behind the content of a page.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The kinds of [SketchPaper].
///
/// {@category Theme}
enum SketchPaperKind {
  /// A plain colour.
  plain,

  /// Lines across the page, with a margin line at the start.
  ruled,

  /// Squares over the page.
  grid,

  /// Dots over the page.
  dots,

  /// An image of your own.
  image,
}

/// The paper behind the content of a page ([SketchScreen]): a plain colour,
/// lines, squares, dots or an image. Set it in [SketchThemeData.paper]. A null
/// [color], [lineColor] or [marginColor] uses the theme's.
///
/// ```dart
/// SketchThemeData.light().copyWith(paper: const SketchPaper.ruled(gap: 28, margin: 64))
/// ```
///
/// {@category Theme}
@immutable
class SketchPaper extends Decoration {
  const SketchPaper._(
    this.kind, {
    this.gap = 24,
    this.margin,
    this.lineWidth = 1,
    this.color,
    this.lineColor,
    this.marginColor,
    this.image,
  });

  /// A plain colour. The default.
  static const SketchPaper plain = SketchPaper._(SketchPaperKind.plain);

  /// Lines [gap] apart and, with a [margin], a line down the page that far from
  /// the start.
  const SketchPaper.ruled({
    double gap = 28,
    double? margin = 64,
    double lineWidth = 1,
    Color? color,
    Color? lineColor,
    Color? marginColor,
  }) : this._(
         SketchPaperKind.ruled,
         gap: gap,
         margin: margin,
         lineWidth: lineWidth,
         color: color,
         lineColor: lineColor,
         marginColor: marginColor,
       );

  /// Squares with a width of [gap].
  const SketchPaper.grid({
    double gap = 20,
    double lineWidth = 1,
    Color? color,
    Color? lineColor,
  }) : this._(
         SketchPaperKind.grid,
         gap: gap,
         lineWidth: lineWidth,
         color: color,
         lineColor: lineColor,
       );

  /// Dots, [gap] apart.
  const SketchPaper.dots({
    double gap = 20,
    double lineWidth = 1,
    Color? color,
    Color? lineColor,
  }) : this._(
         SketchPaperKind.dots,
         gap: gap,
         lineWidth: lineWidth,
         color: color,
         lineColor: lineColor,
       );

  /// An [image] over the [color]. To repeat a small image, set its `repeat`.
  const SketchPaper.image(DecorationImage image, {Color? color})
    : this._(SketchPaperKind.image, image: image, color: color);

  /// The kind of paper.
  final SketchPaperKind kind;

  /// The distance between two lines or dots.
  final double gap;

  /// How far the margin line is from the start; null shows none. The content of
  /// a [SketchScreen] begins after it.
  final double? margin;

  /// The width of the lines. Dots are twice as wide.
  final double lineWidth;

  /// The colour of the paper; null uses [SketchColors.paper].
  final Color? color;

  /// The colour of the lines and dots; null uses [SketchColors.hairline].
  final Color? lineColor;

  /// The colour of the margin line; null uses [SketchColors.danger] at half its
  /// opacity.
  final Color? marginColor;

  /// The image of [SketchPaper.image].
  final DecorationImage? image;

  /// Whether it is only a plain colour.
  bool get isPlain => kind == SketchPaperKind.plain;

  /// This paper with [paper], [line] and [margin] in place of the colours that
  /// are null.
  SketchPaper resolve({
    required Color paper,
    required Color line,
    required Color margin,
  }) => SketchPaper._(
    kind,
    gap: gap,
    margin: this.margin,
    lineWidth: lineWidth,
    color: color ?? paper,
    lineColor: lineColor ?? line,
    marginColor: marginColor ?? margin,
    image: image,
  );

  /// The paper at [t] between [a] and [b]. If they are of different kinds, it
  /// changes half way.
  static SketchPaper lerp(SketchPaper a, SketchPaper b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    if (a.kind != b.kind || a.image != b.image) return t < 0.5 ? a : b;
    double n(double x, double y) => x + (y - x) * t;
    final ma = a.margin;
    final mb = b.margin;
    return SketchPaper._(
      a.kind,
      gap: n(a.gap, b.gap),
      margin: ma == null || mb == null ? (t < 0.5 ? ma : mb) : n(ma, mb),
      lineWidth: n(a.lineWidth, b.lineWidth),
      color: Color.lerp(a.color, b.color, t),
      lineColor: Color.lerp(a.lineColor, b.lineColor, t),
      marginColor: Color.lerp(a.marginColor, b.marginColor, t),
      image: a.image,
    );
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _PaperPainter(this, onChanged);

  @override
  bool operator ==(Object other) =>
      other is SketchPaper &&
      other.kind == kind &&
      other.gap == gap &&
      other.margin == margin &&
      other.lineWidth == lineWidth &&
      other.color == color &&
      other.lineColor == lineColor &&
      other.marginColor == marginColor &&
      other.image == image;

  @override
  int get hashCode => Object.hash(
    kind,
    gap,
    margin,
    lineWidth,
    color,
    lineColor,
    marginColor,
    image,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SketchPaperKind>('kind', kind))
      ..add(DoubleProperty('gap', gap))
      ..add(DoubleProperty('margin', margin, defaultValue: null))
      ..add(DoubleProperty('lineWidth', lineWidth, defaultValue: 1))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('lineColor', lineColor, defaultValue: null))
      ..add(ColorProperty('marginColor', marginColor, defaultValue: null));
  }
}

class _PaperPainter extends BoxPainter {
  _PaperPainter(this.paper, super.onChanged);

  final SketchPaper paper;
  DecorationImagePainter? _image;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    final rect = offset & size;
    final ground = paper.color;
    if (ground != null) canvas.drawRect(rect, Paint()..color = ground);
    final gap = paper.gap;
    final ink = paper.lineColor;
    switch (paper.kind) {
      case SketchPaperKind.plain:
        return;
      case SketchPaperKind.image:
        final image = paper.image;
        if (image == null) return;
        _image ??= image.createPainter(onChanged ?? () {});
        _image!.paint(canvas, rect, null, configuration);
        return;
      case SketchPaperKind.ruled:
      case SketchPaperKind.grid:
      case SketchPaperKind.dots:
        break;
    }
    if (ink == null || !(gap > 0)) return;
    final line = Paint()
      ..color = ink
      ..strokeWidth = paper.lineWidth;
    canvas
      ..save()
      ..clipRect(rect);
    // Lines on the half pixel, so a 1 px line lands on one row.
    double on(double v) => v.floorToDouble() + 0.5;
    switch (paper.kind) {
      case SketchPaperKind.ruled:
        for (var y = rect.top + gap * 2; y < rect.bottom; y += gap) {
          canvas.drawLine(
            Offset(rect.left, on(y)),
            Offset(rect.right, on(y)),
            line,
          );
        }
        final margin = paper.margin;
        final edge = paper.marginColor;
        if (margin != null && edge != null) {
          final x = configuration.textDirection == TextDirection.rtl
              ? rect.right - margin
              : rect.left + margin;
          canvas.drawLine(
            Offset(on(x), rect.top),
            Offset(on(x), rect.bottom),
            line..color = edge,
          );
        }
      case SketchPaperKind.grid:
        for (var y = rect.top + gap; y < rect.bottom; y += gap) {
          canvas.drawLine(
            Offset(rect.left, on(y)),
            Offset(rect.right, on(y)),
            line,
          );
        }
        for (var x = rect.left + gap; x < rect.right; x += gap) {
          canvas.drawLine(
            Offset(on(x), rect.top),
            Offset(on(x), rect.bottom),
            line,
          );
        }
      case SketchPaperKind.dots:
        final points = <Offset>[
          for (var y = rect.top + gap; y < rect.bottom; y += gap)
            for (var x = rect.left + gap; x < rect.right; x += gap)
              Offset(x, y),
        ];
        canvas.drawPoints(
          ui.PointMode.points,
          points,
          line
            ..strokeWidth = paper.lineWidth * 2
            ..strokeCap = StrokeCap.round,
        );
      case SketchPaperKind.plain:
      case SketchPaperKind.image:
        break;
    }
    canvas.restore();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }
}
