import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Underlines a text without cutting through letters such as "y" and "p".
class CivicUnderlined extends StatelessWidget {
  /// [child] in [style].
  const CivicUnderlined({super.key, required this.style, required this.child});

  /// The text style with its underline.
  final TextStyle style;

  /// The text.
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

  /// The thickness up to which the line crosses the letters.
  static const double _thin = 1.5;

  /// How far the normal line is above the lower one, as a fraction of the text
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

  /// The colour of the line; null when the text draws it itself.
  final Color? ink;
  final double thickness;

  /// How far the line is above its lower place.
  final double raised;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnderline(ink, thickness, raised);

  @override
  void updateRenderObject(BuildContext context, _RenderUnderline renderObject) {
    renderObject.update(ink, thickness, raised);
  }
}

/// A word.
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

/// A line of text, for the place of its underline.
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

  /// The height at which the underline is drawn.
  double get at => depth.isFinite ? depth : foot;
}
