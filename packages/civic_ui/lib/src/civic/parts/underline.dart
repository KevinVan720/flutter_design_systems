import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Keeps an underline clear of the letters' feet without moving the label, at
/// one depth along each line of words: right to left every line, for Arabic
/// descenders; left to right a line as thick as the one under a pointer, which
/// would cover the feet (a "pay" read as "pav"). A thin line crosses them, as
/// the text draws it.
class CivicUnderlined extends StatelessWidget {
  /// Applies [style] to [child].
  const CivicUnderlined({super.key, required this.style, required this.child});

  /// The label style and its decoration.
  final TextStyle style;

  /// A label, optionally accompanied by a glyph.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = style.decorationColor ?? style.color;
    final thickness = style.decorationThickness ?? 1;
    final double clear;
    if (ink == null ||
        style.decoration?.contains(TextDecoration.underline) != true) {
      clear = 0;
    } else if (Directionality.of(context) == TextDirection.rtl) {
      clear = 1;
    } else if ((style.decorationStyle ?? TextDecorationStyle.solid) ==
        TextDecorationStyle.solid) {
      clear = (thickness - _thin).clamp(0.0, 1.0);
    } else {
      clear = 0;
    }
    final size = MediaQuery.textScalerOf(context).scale(
      style.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 19,
    );
    // One tree whoever draws the line, so the label keeps its state.
    return _Underline(
      ink: clear == 0 ? null : ink,
      thickness: size / 19 * thickness,
      raised: (1 - clear) * _drop * size,
      // The words keep their decoration, so the painter knows them from a
      // glyph, in a colour that draws nothing. Not transparent black: the
      // text engine reads that as no colour at all and draws the words' own
      // underline in their colour, through the letters, beside this one.
      child: DefaultTextStyle.merge(
        style: clear == 0
            ? style
            : style.copyWith(decorationColor: const Color(0x00FFFFFF)),
        child: child,
      ),
    );
  }

  /// The thickest line the text draws itself, through the feet; one thicker by
  /// 1 stands clear of them, one between is on its way there.
  static const double _thin = 1.5;

  /// How far over the clear line the text's own stands, a share of the type's
  /// size.
  static const double _drop = 0.24;
}

class _Underline extends SingleChildRenderObjectWidget {
  const _Underline({
    required this.ink,
    required this.thickness,
    required this.raised,
    required super.child,
  });

  /// The line's colour; null: the text draws its own.
  final Color? ink;
  final double thickness;

  /// How far over its clear place the line stands.
  final double raised;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnderline(ink, thickness, raised);

  @override
  void updateRenderObject(BuildContext context, _RenderUnderline renderObject) {
    renderObject.update(ink, thickness, raised);
  }
}

/// A run of anything but white space: a word, or a run of glyphs.
final _word = RegExp(r'\S+');

class _RenderUnderline extends RenderProxyBox {
  _RenderUnderline(this.ink, this.thickness, this.raised);

  Color? ink;
  double thickness;
  double raised;

  void update(Color? nextInk, double nextThickness, double nextRaised) {
    if (ink == nextInk && thickness == nextThickness && raised == nextRaised) {
      return;
    }
    ink = nextInk;
    thickness = nextThickness;
    raised = nextRaised;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final ink = this.ink;
    if (ink == null || ink.a == 0) return;
    final canvas = context.canvas;
    final paint = Paint()..color = ink;
    void underline(RenderObject node) {
      if (node is RenderParagraph) {
        // Icons paint a paragraph too, but do not inherit the label's decoration.
        if (node.text.style?.decoration?.contains(TextDecoration.underline) !=
            true) {
          return;
        }
        // One line under each line of words, from its first word's edge to
        // its last's, as deep as its deepest word's box: clear of Arabic
        // descenders. Drawn box by box it stepped up at every space between
        // Arabic words, whose face is shallower than Noto Sans Arabic's.
        final words = [
          for (final word in _word.allMatches(node.text.toPlainText()))
            TextSelection(baseOffset: word.start, extentOffset: word.end),
        ];
        // The lines, by their foot: boxes as tall as their line share it.
        final lines = <double, _Line>{};
        for (final word in words) {
          for (final box in node.getBoxesForSelection(
            word,
            boxHeightStyle: ui.BoxHeightStyle.max,
          )) {
            (lines[box.bottom] ??= _Line(
              box.top,
              box.bottom,
            )).span(box.left, box.right);
          }
        }
        for (final word in words) {
          for (final box in node.getBoxesForSelection(word)) {
            final middle = (box.top + box.bottom) / 2;
            for (final line in lines.values) {
              if (middle >= line.top && middle <= line.foot) {
                line.reach(box.bottom);
                break;
              }
            }
          }
        }
        if (lines.isEmpty) return;
        canvas.save();
        canvas.translate(offset.dx, offset.dy);
        canvas.transform(node.getTransformTo(this).storage);
        for (final line in lines.values) {
          canvas.drawRect(
            Rect.fromLTWH(
              line.left,
              line.at - raised,
              line.right - line.left,
              thickness,
            ),
            paint,
          );
        }
        canvas.restore();
      } else {
        node.visitChildren(underline);
      }
    }

    visitChildren(underline);
  }
}

/// A line of words under construction: its top and foot, its ends, and
/// how deep its deepest word's box reaches.
class _Line {
  _Line(this.top, this.foot);

  final double top;
  final double foot;
  double left = double.infinity;
  double right = double.negativeInfinity;
  double depth = double.negativeInfinity;

  void span(double from, double to) {
    left = math.min(left, from);
    right = math.max(right, to);
  }

  void reach(double bottom) => depth = math.max(depth, bottom);

  /// Where the line is drawn: under its deepest word, or its foot.
  double get at => depth.isFinite ? depth : foot;
}
