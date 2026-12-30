/// Settings for the gloss of surfaces and the texture of the page.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawMarks;

/// How glossy surfaces are.
@immutable
class GlossGlaze {
  /// A gloss of your own.
  const GlossGlaze({this.strength = 1, this.highlight = .34, this.lens = 1});

  /// How strong the reflected light is, against Gloss's own.
  final double strength;

  /// How far down the highlight goes, as a share of the surface.
  final double highlight;

  /// How strong the highlight along the top is.
  final double lens;

  /// Matte, without a highlight.
  static const matte = GlossGlaze(strength: .15, lens: 0);

  /// A short, soft highlight.
  static const satin = GlossGlaze(strength: .6, highlight: .22, lens: .55);

  /// Gloss's own.
  static const glossy = GlossGlaze();

  /// The most polished.
  static const candy = GlossGlaze(strength: 1.2, highlight: .48, lens: 1.35);

  /// A copy with the given values replaced.
  GlossGlaze copyWith({double? strength, double? highlight, double? lens}) =>
      GlossGlaze(
        strength: strength ?? this.strength,
        highlight: highlight ?? this.highlight,
        lens: lens ?? this.lens,
      );
  @override
  bool operator ==(Object other) =>
      other is GlossGlaze &&
      other.strength == strength &&
      other.highlight == highlight &&
      other.lens == lens;
  @override
  int get hashCode => Object.hash(strength, highlight, lens);

  /// Between two finishes.
  static GlossGlaze lerp(GlossGlaze a, GlossGlaze b, double t) => a == b
      ? a
      : GlossGlaze(
          strength: a.strength + (b.strength - a.strength) * t,
          highlight: a.highlight + (b.highlight - a.highlight) * t,
          lens: a.lens + (b.lens - a.lens) * t,
        );
}

/// The page's texture, or a [Decoration] of your own.
@immutable
class GlossPageTexture {
  const GlossPageTexture._(this._decoration);

  /// No texture.
  static const plain = GlossPageTexture._(null);

  /// Fine horizontal stripes.
  factory GlossPageTexture.pinstripes({
    double spacing = 5,
    double opacity = .065,
  }) => GlossPageTexture._(_Grain(_Texture.stripes, spacing, opacity));

  /// Fine metal grain.
  static const brushed = GlossPageTexture._(_Grain(_Texture.brushed, 3, .10));

  /// Woven linen.
  static const linen = GlossPageTexture._(_Grain(_Texture.linen, 4, .10));

  /// A decoration of your own, such as a [BoxDecoration] with an image.
  const GlossPageTexture.decoration(Decoration decoration)
    : _decoration = decoration;
  final Decoration? _decoration;

  /// The texture over [color], behind the page.
  Widget page(Color color, Widget child) {
    final decoration = switch (_decoration) {
      final _Grain grain => grain.on(color),
      final other => other,
    };
    return ColoredBox(
      color: color,
      child: decoration == null
          ? child
          // What scrolls on it is a layer of its own: the texture isn't drawn anew for it.
          : DecoratedBox(
              decoration: decoration,
              child: RepaintBoundary(child: child),
            ),
    );
  }
}

enum _Texture { stripes, brushed, linen }

class _Grain extends Decoration {
  const _Grain(this.kind, this.spacing, this.opacity, {this.light = false});
  final _Texture kind;
  final double spacing, opacity;

  /// Whether the stripes are light, which a dark page needs. Metal and linen
  /// have both.
  final bool light;

  /// This texture on a page in [color].
  _Grain on(Color color) => _Grain(
    kind,
    spacing,
    opacity,
    light: kind == _Texture.stripes && color.computeLuminance() < .18,
  );

  @override
  bool operator ==(Object other) =>
      other is _Grain &&
      other.kind == kind &&
      other.spacing == spacing &&
      other.opacity == opacity &&
      other.light == light;

  @override
  int get hashCode => Object.hash(kind, spacing, opacity, light);

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _GrainPainter(this);
}

class _GrainPainter extends BoxPainter {
  _GrainPainter(this.texture);
  final _Grain texture;
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    if (texture.spacing <= 0 || !texture.spacing.isFinite) return;
    // A page has thousands of lines, and a browser draws lines one by one.
    final ratio = configuration.devicePixelRatio;
    final lines = RawMarks(pixelRatio: ratio);
    final shine = RawMarks(pixelRatio: ratio);
    void line(RawMarks into, double from, double to, double y) =>
        into.addLine(Offset(from, y), Offset(to, y), _lineWidth);

    var row = 0;
    for (var y = rect.top; y < rect.bottom; y += texture.spacing, row++) {
      if (texture.kind == _Texture.brushed) {
        for (
          var x = rect.left - 30 + (row * 17) % 23;
          x < rect.right;
          x += 43
        ) {
          line(lines, x, x + 12 + (row * 7) % 17, y);
        }
      } else {
        line(lines, rect.left, rect.right, y);
      }
      if (texture.kind != _Texture.stripes) {
        line(shine, rect.left, rect.right, y + 1);
      }
    }
    if (texture.kind == _Texture.linen) {
      for (var x = rect.left; x < rect.right; x += texture.spacing) {
        shine.addLine(Offset(x, rect.top), Offset(x, rect.bottom), _lineWidth);
      }
    }
    final alpha = texture.opacity.clamp(0.0, 1.0);
    canvas
      ..save()
      ..clipRect(rect);
    lines.paint(
      canvas,
      Color.from(
        alpha: alpha,
        red: texture.light ? 1 : 0,
        green: texture.light ? 1 : 0,
        blue: texture.light ? 1 : 0,
      ),
    );
    shine.paint(canvas, const Color(0xFFFFFFFF).withValues(alpha: alpha));
    canvas.restore();
  }

  static const double _lineWidth = .65;
}
