/// How Brutalism draws a surface: with a border, a hard shadow, a press that
/// moves it into its shadow, and the mark of the keyboard focus.
///
/// All components use [BrutalSurface], or [AnimatedBrutalSurface] when they
/// change with their state.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'options.dart';
import 'theme.dart';
import 'shared/keyed_row.dart';
import 'shared/outside.dart';

/// A hard shadow for one component, in its style, instead of
/// [BrutalThemeData.shadow].
///
/// ```dart
/// BrutalStyle(slots: {brutalShadowSlot: WidgetStatePropertyAll(BrutalShadow(offset: Offset(8, 8), fill: BrutalShadowFill.hatched))})
/// ```
const brutalShadowSlot = RawStyleSlot<BrutalShadow>(
  'brutal.shadow',
  lerp: BrutalShadow.lerp,
);

/// How a [BrutalSurface] looks.
@immutable
class BrutalSurfaceDecoration with Diagnosticable {
  /// A surface in the colour [fill] with a border in the colour [border].
  const BrutalSurfaceDecoration({
    required this.fill,
    required this.border,
    required this.foreground,
    this.shadow = const Color(0x00000000),
    this.travel = 0,
    this.focus = const Color(0x00000000),
    this.borderWidth,
    this.shape,
    this.corners,
    this.iconColor,
    this.shadows,
    this.depth,
    this.motion,
    this.backgroundBuilder,
    this.foregroundBuilder,
    this.states = const <WidgetState>{},
    this.cast,
  }) : assert(travel >= 0 && travel <= 1),
       assert(borderWidth == null || borderWidth >= 0);

  /// The colour of the surface.
  final Color fill;

  /// The colour of the border; transparent for none.
  final Color border;

  /// The colour of text and icons.
  final Color foreground;

  /// The colour of the hard shadow; transparent for none.
  final Color shadow;

  /// How far the surface has moved into its shadow: 0 not at all, 1 so far that
  /// the shadow is covered.
  final double travel;

  /// The colour of the keyboard focus; transparent for none.
  final Color focus;

  /// The width of the border; null uses [BrutalThemeData.borderWidth]. A cell
  /// that shares its borders has 0.
  final double? borderWidth;

  /// The shape; null uses [BrutalThemeData.shape]. The border, the shadow and
  /// the keyboard focus follow it.
  final OutlinedBorder? shape;

  /// The corners, with the radii of [BrutalThemeData.cornerScale]. [shape]
  /// comes before them.
  final RawCorners? corners;

  /// The colour of icons; null uses [foreground].
  final Color? iconColor;

  /// Ordinary shadows instead of the hard one; null keeps the hard one, and an
  /// empty list has none.
  final List<BoxShadow>? shadows;

  /// How far the hard shadow is from the surface, as a part of the theme's
  /// distance; null is 1, and 0 has no shadow.
  final double? depth;

  /// How an [AnimatedBrutalSurface] changes to this one; null uses the
  /// surface's own animation.
  final RawMotion? motion;

  /// Builds something behind the content for the [states].
  final RawStyleWidgetBuilder? backgroundBuilder;

  /// Builds something around the content for the [states].
  final RawStyleWidgetBuilder? foregroundBuilder;

  /// The states for [backgroundBuilder] and [foregroundBuilder].
  final Set<WidgetState> states;

  /// The component's own hard shadow ([brutalShadowSlot]); null uses
  /// [BrutalThemeData.shadow]. Its colour is [shadow].
  final BrutalShadow? cast;

  /// A copy with the given values replaced.
  BrutalSurfaceDecoration copyWith({
    Color? fill,
    Color? border,
    Color? foreground,
    Color? shadow,
    double? travel,
    Color? focus,
    double? borderWidth,
    OutlinedBorder? shape,
    RawCorners? corners,
    Color? iconColor,
    List<BoxShadow>? shadows,
    double? depth,
    RawMotion? motion,
    RawStyleWidgetBuilder? backgroundBuilder,
    RawStyleWidgetBuilder? foregroundBuilder,
    Set<WidgetState>? states,
    BrutalShadow? cast,
  }) => BrutalSurfaceDecoration(
    fill: fill ?? this.fill,
    border: border ?? this.border,
    foreground: foreground ?? this.foreground,
    shadow: shadow ?? this.shadow,
    travel: travel ?? this.travel,
    focus: focus ?? this.focus,
    borderWidth: borderWidth ?? this.borderWidth,
    shape: shape ?? this.shape,
    corners: corners ?? this.corners,
    iconColor: iconColor ?? this.iconColor,
    shadows: shadows ?? this.shadows,
    depth: depth ?? this.depth,
    motion: motion ?? this.motion,
    backgroundBuilder: backgroundBuilder ?? this.backgroundBuilder,
    foregroundBuilder: foregroundBuilder ?? this.foregroundBuilder,
    states: states ?? this.states,
    cast: cast ?? this.cast,
  );

  /// A surface between [a] and [b].
  static BrutalSurfaceDecoration lerp(
    BrutalSurfaceDecoration a,
    BrutalSurfaceDecoration b,
    double t,
  ) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return BrutalSurfaceDecoration(
      fill: c(a.fill, b.fill),
      border: c(a.border, b.border),
      foreground: c(a.foreground, b.foreground),
      shadow: c(a.shadow, b.shadow),
      travel: (a.travel + (b.travel - a.travel) * t).clamp(0.0, 1.0),
      focus: c(a.focus, b.focus),
      borderWidth: a.borderWidth == null || b.borderWidth == null
          ? (t < 0.5 ? a.borderWidth : b.borderWidth)
          : a.borderWidth! + (b.borderWidth! - a.borderWidth!) * t,
      shape: a.shape == null || b.shape == null
          ? (t < 0.5 ? a.shape : b.shape)
          : (OutlinedBorder.lerp(a.shape, b.shape, t) ?? b.shape),
      corners: t < 0.5 ? a.corners : b.corners,
      iconColor: Color.lerp(a.iconColor, b.iconColor, t),
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
      depth: a.depth == null && b.depth == null
          ? null
          : (a.depth ?? 1) + ((b.depth ?? 1) - (a.depth ?? 1)) * t,
      motion: t < 0.5 ? a.motion : b.motion,
      backgroundBuilder: t < 0.5 ? a.backgroundBuilder : b.backgroundBuilder,
      foregroundBuilder: t < 0.5 ? a.foregroundBuilder : b.foregroundBuilder,
      states: t < 0.5 ? a.states : b.states,
      cast: a.cast == null || b.cast == null
          ? (t < 0.5 ? a.cast : b.cast)
          : BrutalShadow.lerp(a.cast!, b.cast!, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BrutalSurfaceDecoration &&
      other.fill == fill &&
      other.border == border &&
      other.foreground == foreground &&
      other.shadow == shadow &&
      other.travel == travel &&
      other.focus == focus &&
      other.borderWidth == borderWidth &&
      other.shape == shape &&
      other.corners == corners &&
      other.iconColor == iconColor &&
      listEquals(other.shadows, shadows) &&
      other.depth == depth &&
      other.motion == motion &&
      other.backgroundBuilder == backgroundBuilder &&
      other.foregroundBuilder == foregroundBuilder &&
      setEquals(other.states, states) &&
      other.cast == cast;

  @override
  int get hashCode => Object.hash(
    fill,
    border,
    foreground,
    shadow,
    travel,
    focus,
    borderWidth,
    shape,
    corners,
    iconColor,
    shadows == null ? null : Object.hashAll(shadows!),
    depth,
    motion,
    backgroundBuilder,
    foregroundBuilder,
    Object.hashAllUnordered(states),
    cast,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('border', border))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('shadow', shadow))
      ..add(DoubleProperty('travel', travel))
      ..add(ColorProperty('focus', focus))
      ..add(DoubleProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawCorners>('corners', corners, defaultValue: null),
      )
      ..add(ColorProperty('iconColor', iconColor, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(DoubleProperty('depth', depth, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<BrutalShadow>('cast', cast, defaultValue: null),
      );
  }
}

/// A surface as all components have it, for your own components too: a colour,
/// a border, a hard shadow and the mark of the keyboard focus.
///
/// [decoration] says how it looks, and what it leaves out comes from the theme.
/// A surface has the size of its content; where something above cuts off what
/// sticks out, leave space for the shadow.
///
/// ```dart
/// BrutalSurface(decoration: BrutalSurfaceDecoration(fill: colors.surface, border: colors.foreground, foreground: colors.foreground, shadow: colors.foreground), child: const Padding(padding: EdgeInsets.all(16), child: Text('Raw')))
/// ```
class BrutalSurface extends StatelessWidget {
  /// A surface with [child].
  const BrutalSurface({
    super.key,
    required this.decoration,
    this.child,
    this.clipBehavior = Clip.none,
  });

  /// How it looks.
  final BrutalSurfaceDecoration decoration;

  /// The content, inside the border.
  final Widget? child;

  /// Whether [child] is cut to the shape of the surface. [Clip.none] doesn't
  /// cut it; every other value does, so that the cells of a group take its
  /// corners. A square surface cuts nothing.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final theme = BrutalTheme.of(context);
    final cast = decoration.cast ?? theme.shadow;
    final shift = cast.shiftIn(direction) * (decoration.depth ?? 1);
    final width = decoration.borderWidth ?? theme.borderWidth;
    final alone =
        (width > 0 && decoration.border.a > 0) ||
        decoration.shadow.a > 0 ||
        (decoration.shadows?.isNotEmpty ?? false);
    final shape =
        decoration.shape ??
        (decoration.corners == null
            ? null
            : theme.cornerScale.borderOf(decoration.corners!)) ??
        (alone ? theme.shape : null);
    final moved = switch (theme.press) {
      BrutalPress.sink => shift * decoration.travel,
      BrutalPress.lift => -shift * (decoration.travel / 2),
      BrutalPress.none => Offset.zero,
    };
    // A shaped group's cells are cut to its outline, half way into its rule,
    // and the rule is drawn over them: their fills take its corners, with
    // no seam where a fill meets the rule.
    final cut = clipBehavior != Clip.none && shape != null && width > 0;
    _SurfacePainter painter(_SurfaceLayer layer) => _SurfacePainter(
      face: decoration,
      width: width,
      shift: shift,
      moved: moved,
      shape: shape,
      line: theme.borderLine,
      shadow: cast,
      focusStyle: theme.focusStyle,
      direction: direction,
      layer: layer,
    );
    var content = _content(context, shape, direction);
    if (cut && content != null) {
      content = ClipPath(
        clipBehavior: clipBehavior,
        clipper: _InsideRule(
          shape: shape,
          width: width,
          single: theme.borderLine == BrutalBorderLine.single,
          direction: direction,
        ),
        // The rule that marks a cell takes the outline's corners too.
        child: BrutalRowsIn(
          shape: shape,
          rule: width,
          within: true,
          child: content,
        ),
      );
    }
    return CustomPaint(
      painter: painter(cut ? _SurfaceLayer.under : _SurfaceLayer.all),
      foregroundPainter: cut ? painter(_SurfaceLayer.rule) : null,
      child: Transform.translate(
        offset: moved,
        child: Padding(padding: EdgeInsets.all(width), child: content),
      ),
    );
  }

  Widget? _content(
    BuildContext context,
    OutlinedBorder? shape,
    TextDirection direction,
  ) {
    var content = child;
    if (content != null) {
      content = IconTheme.merge(
        data: IconThemeData(
          color: decoration.iconColor ?? decoration.foreground,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: decoration.foreground),
          child: content,
        ),
      );
    }
    final over = decoration.foregroundBuilder;
    if (over != null) content = over(context, decoration.states, content);
    final under = decoration.backgroundBuilder;
    if (under == null) return content;
    final drawn = under(context, decoration.states, null);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: shape == null
              ? ClipRect(child: drawn)
              : ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: direction,
                  ),
                  child: drawn,
                ),
        ),
        ?content,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<BrutalSurfaceDecoration>('decoration', decoration),
    );
  }
}

// What a surface's painter draws: all of it, all but its rule (under a cut
// group's cells), or its rule alone (over them).
enum _SurfaceLayer { all, under, rule }

// A face's outline inside its rule, in its content's frame (the content
// stands inside the rule): half way into a single rule, inside a double
// one, so the cells' fills end under it.
class _InsideRule extends CustomClipper<Path> {
  const _InsideRule({
    required this.shape,
    required this.width,
    required this.single,
    required this.direction,
  });

  final OutlinedBorder shape;
  final double width;
  final bool single;
  final TextDirection direction;

  @override
  Path getClip(Size size) {
    final face = Rect.fromLTWH(
      -width,
      -width,
      size.width + 2 * width,
      size.height + 2 * width,
    );
    return shape
        .copyWith(side: BorderSide(width: single ? width / 2 : width))
        .getInnerPath(face, textDirection: direction);
  }

  @override
  bool shouldReclip(_InsideRule old) =>
      old.shape != shape ||
      old.width != width ||
      old.single != single ||
      old.direction != direction;
}

class _SurfacePainter extends CustomPainter {
  _SurfacePainter({
    required this.face,
    required this.width,
    required this.shift,
    required this.moved,
    required this.shape,
    required this.line,
    required this.shadow,
    required this.focusStyle,
    required this.direction,
    this.layer = _SurfaceLayer.all,
  });

  final _SurfaceLayer layer;

  final BrutalSurfaceDecoration face;
  final double width;
  final Offset shift;
  final Offset moved;
  final OutlinedBorder? shape;
  final BrutalBorderLine line;
  final BrutalShadow shadow;
  final BrutalFocusStyle focusStyle;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rest = Offset.zero & size;
    final shadowRect = rest.shift(shift);
    final faceRect = rest.shift(moved);
    if (layer == _SurfaceLayer.rule) {
      if (face.border.a > 0 && width > 0) {
        final shaped = shape;
        if (shaped == null) {
          _paintSquareRule(canvas, faceRect);
        } else {
          _paintShapedRule(canvas, faceRect, shaped);
        }
      }
      return;
    }
    final ruled = layer == _SurfaceLayer.all;
    final raw = face.shadows;
    final hasShadow = raw == null && face.shadow.a > 0 && shadow.casts;
    final shaped = shape;
    if (raw != null) {
      for (final s in raw) {
        final rect = faceRect.shift(s.offset).inflate(s.spreadRadius);
        final paint = s.toPaint();
        if (shaped == null) {
          canvas.drawRect(rect, paint);
        } else {
          canvas.drawPath(
            brutalOutside(
              shaped,
              faceRect.shift(s.offset),
              s.spreadRadius,
              direction,
            ),
            paint,
          );
        }
      }
    }
    // The shadow is hidden when the face sits on it (a sunk press).
    final hidden =
        face.travel >= 1 &&
        moved == shift &&
        shadow.fill != BrutalShadowFill.outline;
    final bar = focusStyle.form == BrutalFocusForm.bar && face.focus.a > 0;
    if (hasShadow && !hidden) {
      _paintShadow(canvas, shadowRect, shaped);
      if (bar) {
        _paintFocusBar(
          canvas,
          shadowRect,
          face.focus,
          focusStyle.width,
          shape: shaped,
          direction: direction,
        );
      }
    }
    if (shaped == null) {
      if (face.fill.a > 0) {
        canvas.drawRect(faceRect, Paint()..color = face.fill);
      }
      if (ruled && face.border.a > 0 && width > 0) {
        _paintSquareRule(canvas, faceRect);
      }
    } else {
      if (face.fill.a > 0) {
        canvas.drawPath(
          shaped.getOuterPath(faceRect, textDirection: direction),
          Paint()..color = face.fill,
        );
      }
      if (ruled && face.border.a > 0 && width > 0) {
        _paintShapedRule(canvas, faceRect, shaped);
      }
    }
    if (bar && (!hasShadow || hidden)) {
      _paintFocusBar(
        canvas,
        faceRect.deflate(width),
        face.focus,
        focusStyle.width,
        shape: shaped,
        direction: direction,
        clipTo: faceRect,
      );
    }
    if (focusStyle.form == BrutalFocusForm.outline && face.focus.a > 0) {
      final out = focusStyle.gap + focusStyle.width / 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = focusStyle.width
        ..color = face.focus;
      if (shaped == null) {
        canvas.drawRect(faceRect.inflate(out), paint);
      } else {
        canvas.drawPath(brutalOutside(shaped, faceRect, out, direction), paint);
      }
    }
  }

  void _paintShadow(Canvas canvas, Rect rect, OutlinedBorder? shaped) {
    final paint = Paint()..color = face.shadow;
    final path = shaped == null
        ? (Path()..addRect(rect))
        : shaped.getOuterPath(rect, textDirection: direction);
    switch (shadow.fill) {
      case BrutalShadowFill.solid:
        if (shaped == null) {
          canvas.drawRect(rect, paint);
        } else {
          canvas.drawPath(path, paint);
        }
      case BrutalShadowFill.outline:
        final w = width > 0 ? width : BrutalMetrics.borderWidth;
        final inner = rect.deflate(w / 2);
        final stroke = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..color = face.shadow;
        if (shaped == null) {
          canvas.drawRect(inner, stroke);
        } else {
          canvas.drawPath(
            shaped.getOuterPath(inner, textDirection: direction),
            stroke,
          );
        }
      case BrutalShadowFill.hatched:
      case BrutalShadowFill.striped:
      case BrutalShadowFill.dotted:
        canvas.save();
        canvas.clipPath(path);
        brutalPaintPattern(
          canvas,
          rect,
          shadow,
          face.shadow,
          ruleWidth: width > 0 ? width : BrutalMetrics.borderWidth,
        );
        canvas.restore();
    }
  }

  void _paintSquareRule(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = face.border;
    if (line == BrutalBorderLine.single) {
      canvas.drawRect(rect.deflate(width / 2), paint..strokeWidth = width);
      return;
    }
    final third = width / 3;
    paint.strokeWidth = third;
    canvas.drawRect(rect.deflate(third / 2), paint);
    canvas.drawRect(rect.deflate(width - third / 2), paint);
  }

  void _paintShapedRule(Canvas canvas, Rect rect, OutlinedBorder shaped) {
    if (line == BrutalBorderLine.single) {
      shaped
          .copyWith(
            side: BorderSide(color: face.border, width: width),
          )
          .paint(canvas, rect, textDirection: direction);
      return;
    }
    final third = width / 3;
    final side = BorderSide(color: face.border, width: third);
    shaped.copyWith(side: side).paint(canvas, rect, textDirection: direction);
    shaped
        .copyWith(side: side)
        .paint(canvas, rect.deflate(2 * third), textDirection: direction);
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      old.face != face ||
      old.width != width ||
      old.shift != shift ||
      old.moved != moved ||
      old.shape != shape ||
      old.line != line ||
      old.shadow != shadow ||
      old.focusStyle != focusStyle ||
      old.direction != direction ||
      old.layer != layer;
}

/// Fills [rect] with the pattern of [shadow] in [color], for a shadow of your
/// own that is hatched, striped or dotted.
///
/// Clip the canvas to the shape of the shadow first. For a solid or an outlined
/// shadow it draws nothing.
void brutalPaintPattern(
  Canvas canvas,
  Rect rect,
  BrutalShadow shadow,
  Color color, {
  double ruleWidth = BrutalMetrics.borderWidth,
}) {
  final weight = shadow.weight ?? ruleWidth;
  final own = shadow.spacing;
  final pitch = own != null && own > 0
      ? own
      : weight *
            switch (shadow.fill) {
              BrutalShadowFill.striped => 4,
              BrutalShadowFill.dotted => 3.5,
              _ => 3,
            };
  final paint = Paint()..color = color;
  switch (shadow.fill) {
    case BrutalShadowFill.dotted:
      final radius = weight;
      // Dots on a grid tied to the canvas, so neighbours' screens line up.
      final x0 = (rect.left / pitch).floorToDouble() * pitch;
      final y0 = (rect.top / pitch).floorToDouble() * pitch;
      for (var y = y0 + pitch / 2; y < rect.bottom + pitch; y += pitch) {
        for (var x = x0 + pitch / 2; x < rect.right + pitch; x += pitch) {
          canvas.drawCircle(Offset(x, y), radius, paint);
        }
      }
    case BrutalShadowFill.hatched:
    case BrutalShadowFill.striped:
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = shadow.fill == BrutalShadowFill.hatched
            ? weight
            : pitch / 2;
      // Lines at the angle, laid across the whole rectangle's diagonal.
      final centre = rect.center;
      final reach = rect.size.longestSide + pitch * 2;
      final along = Offset(math.cos(shadow.angle), -math.sin(shadow.angle));
      final across = Offset(-along.dy, along.dx);
      for (var d = -reach; d <= reach; d += pitch) {
        final mid = centre + across * d;
        canvas.drawLine(mid - along * reach, mid + along * reach, paint);
      }
    case BrutalShadowFill.solid:
    case BrutalShadowFill.outline:
      break;
  }
}

/// A [BrutalSurface] that changes gradually to each new [decoration], as for a
/// press or the keyboard focus.
///
/// The animation is that of the [decoration], else [motion], else
/// [BrutalMotion.press]. With Reduce Motion the change is a short fade.
///
/// ```dart
/// AnimatedBrutalSurface(decoration: pressed ? resting.copyWith(travel: 1) : resting, child: const Text('Buy'))
/// ```
class AnimatedBrutalSurface extends StatefulWidget {
  /// A surface with [child] that changes to [decoration].
  const AnimatedBrutalSurface({
    super.key,
    required this.decoration,
    this.motion,
    this.child,
    this.builder,
    this.ground,
    this.clipBehavior = Clip.none,
  }) : assert(child == null || builder == null, 'child or builder, not both');

  /// How it looks.
  final BrutalSurfaceDecoration decoration;

  /// The animation; null uses [BrutalMotion.press].
  final RawMotion? motion;

  /// The content.
  final Widget? child;

  /// Builds the content instead of [child], with the text colour at that
  /// moment, so that the text can always be read while the surface changes its
  /// colour.
  final Widget Function(BuildContext context, Color foreground)? builder;

  /// The colour behind the content when something below the surface draws it;
  /// null uses that of [decoration].
  final Color? ground;

  /// Whether [child] is cut to the shape of the surface, as
  /// [BrutalSurface.clipBehavior].
  final Clip clipBehavior;

  @override
  State<AnimatedBrutalSurface> createState() => _AnimatedBrutalSurfaceState();
}

class _AnimatedBrutalSurfaceState extends State<AnimatedBrutalSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..value = 1;
  late BrutalSurfaceDecoration _from = widget.decoration;
  late BrutalSurfaceDecoration _to = widget.decoration;
  late Color _fromGround = widget.ground ?? _from.fill;
  late Color _toGround = _fromGround;

  BrutalSurfaceDecoration get _now =>
      BrutalSurfaceDecoration.lerp(_from, _to, _controller.value).copyWith(
        foreground: RawPalette.lerpForeground(
          _from.foreground,
          _to.foreground,
          _controller.value,
          onA: _fromGround,
          onB: _toGround,
          page: BrutalTheme.of(context).colors.surface,
        ),
      );

  @override
  void didUpdateWidget(AnimatedBrutalSurface old) {
    super.didUpdateWidget(old);
    if (widget.decoration == _to) return;
    _from = _now;
    _to = widget.decoration;
    _fromGround = Color.lerp(_fromGround, _toGround, _controller.value)!;
    _toGround = widget.ground ?? _to.fill;
    _controller.value = 0;
    final motion =
        widget.decoration.motion ??
        widget.motion ??
        BrutalTheme.of(context).motion.press;
    motion.drive(
      _controller,
      1,
      mode: RawMotionScope.of(context),
      effects: true,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final now = _now;
      return BrutalSurface(
        decoration: now,
        clipBehavior: widget.clipBehavior,
        child: widget.builder?.call(context, now.foreground) ?? child,
      );
    },
    child: widget.child,
  );
}

void _paintFocusBar(
  Canvas canvas,
  Rect bounds,
  Color color,
  double width, {
  OutlinedBorder? shape,
  TextDirection direction = TextDirection.ltr,
  Rect? clipTo,
}) {
  if (bounds.isEmpty) return;
  final thickness = math.min(width, bounds.height);
  final bar = Rect.fromLTRB(
    bounds.left,
    bounds.bottom - thickness,
    bounds.right,
    bounds.bottom,
  );
  if (shape == null) {
    canvas.drawRect(bar, Paint()..color = color);
    return;
  }
  canvas.save();
  canvas.clipPath(
    shape.getInnerPath(clipTo ?? bounds, textDirection: direction),
  );
  canvas.drawRect(bar, Paint()..color = color);
  canvas.restore();
}

/// Draws the keyboard focus as a bar inside a cell, along its lower edge.
class BrutalInsetFocusPainter extends CustomPainter {
  /// A bar in this [color].
  BrutalInsetFocusPainter(this.color);

  /// The colour of the bar.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    _paintFocusBar(
      canvas,
      (Offset.zero & size).deflate(BrutalMetrics.focusGap),
      color,
      brutalFocusBar,
    );
  }

  @override
  bool shouldRepaint(BrutalInsetFocusPainter old) => old.color != color;
}

/// Puts the styles of a component on a [BrutalSurfaceDecoration]: the colours
/// with [on], the border, shape, shadows and the rest with [form].
extension BrutalStyleFace on RawStyleOf {
  /// The [decoration] with the colours and the shape of these styles.
  BrutalSurfaceDecoration on(BrutalSurfaceDecoration decoration) {
    final fill = backgroundColor;
    final foreground = foregroundColor;
    final edge = side?.color ?? sideColor;
    if (fill == null && foreground == null && edge == null) {
      return form(decoration);
    }
    return form(
      decoration.copyWith(fill: fill, foreground: foreground, border: edge),
    );
  }

  /// The [decoration] for a cell of a group with these styles, such as a
  /// segment or a row of a menu.
  ///
  /// A cell has no corners of its own, unless its [own] style gives it some. It
  /// is cut to the corners of the group, or inside a [BrutalNest] it has
  /// smaller ones.
  BrutalSurfaceDecoration formCell(
    BuildContext context,
    BrutalSurfaceDecoration decoration, {
    RawStyleOf? own,
  }) {
    final mine = own;
    if (mine != null &&
        (mine.shape != null ||
            mine.borderRadius != null ||
            mine.corners != null)) {
      return form(decoration);
    }
    final cell = form(decoration, outline: false);
    final nest = BrutalNest.maybeOf(context);
    final shape = nest == null
        ? null
        : brutalNestedOutline(nest.outer, nest.inset);
    return shape == null ? cell : cell.copyWith(shape: shape);
  }

  /// The [decoration] with the width of the border and the shape of these
  /// styles, but not their colours. A cell that shares its borders keeps them
  /// shared.
  ///
  /// With [outline] false the shape and the corners stay as they are.
  BrutalSurfaceDecoration form(
    BrutalSurfaceDecoration decoration, {
    bool outline = true,
  }) {
    final side = this.side;
    final radius = outline ? borderRadius : null;
    final shape = !outline
        ? null
        : this.shape ??
              (radius == null
                  ? null
                  : RoundedRectangleBorder(borderRadius: radius));
    final corners = outline ? this.corners : null;
    final iconColor = this.iconColor;
    final shadows = this.shadows;
    final depth = this.depth;
    final motion = this.motion;
    final under = backgroundBuilder;
    final over = foregroundBuilder;
    final cast = slot(brutalShadowSlot);
    if (cast == null &&
        side == null &&
        shape == null &&
        corners == null &&
        iconColor == null &&
        shadows == null &&
        depth == null &&
        motion == null &&
        under == null &&
        over == null) {
      return decoration;
    }
    final shared = decoration.borderWidth == 0;
    return BrutalSurfaceDecoration(
      fill: decoration.fill,
      border: decoration.border,
      foreground: decoration.foreground,
      travel: decoration.travel,
      focus: decoration.focus,
      borderWidth: shared || side == null
          ? decoration.borderWidth
          : (side.style == BorderStyle.none ? 0 : side.width),
      shape: shape ?? decoration.shape,
      corners: corners ?? decoration.corners,
      iconColor: iconColor ?? decoration.iconColor,
      shadows: shadows ?? decoration.shadows,
      depth: depth ?? decoration.depth,
      motion: motion ?? decoration.motion,
      backgroundBuilder: under ?? decoration.backgroundBuilder,
      foregroundBuilder: over ?? decoration.foregroundBuilder,
      states: under == null && over == null ? decoration.states : states,
      cast: cast ?? decoration.cast,
      // A part's own shadow colour, where the part casts one.
      shadow: cast?.color != null && decoration.shadow.a > 0
          ? cast!.color!
          : decoration.shadow,
    );
  }

  /// [base] with the `textStyle` of these styles.
  TextStyle text(TextStyle base) => base.merge(textStyle);

  /// The size of a component with these styles, as in a Material button:
  /// `fixedSize`, else [base], at least `minimumSize` and at most
  /// `maximumSize`.
  Size sizeOf(Size base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    double side(double base, double? fixed, double? min, double? max) {
      final v = fixed != null && fixed.isFinite ? fixed : base;
      final hi = max ?? double.infinity;
      final lo = math.min(min ?? 0, hi);
      return v.clamp(lo, hi);
    }

    return Size(
      side(base.width, fixed?.width, min?.width, max?.width),
      side(base.height, fixed?.height, min?.height, max?.height),
    );
  }

  /// The side of a square component with these styles: the shorter side of
  /// `fixedSize`, else [base], at least the longer side of `minimumSize` and at
  /// most the shorter one of `maximumSize`.
  double squareOf(double base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    final asked = fixed == null
        ? double.infinity
        : math.min(
            fixed.width.isFinite ? fixed.width : double.infinity,
            fixed.height.isFinite ? fixed.height : double.infinity,
          );
    final hi = max == null ? double.infinity : max.shortestSide;
    final lo = math.min(min == null ? 0.0 : min.longestSide, hi);
    return (asked.isFinite ? asked : base).clamp(lo, hi);
  }

  /// The constraints of a component with these styles, as in a Material button.
  /// `minimumSize` and `maximumSize` replace those of [base], and `fixedSize`
  /// sets the size between them.
  BoxConstraints boxOf(BoxConstraints base) {
    final min = minimumSize;
    final max = maximumSize;
    final fixed = fixedSize;
    if (min == null && max == null && fixed == null) return base;
    var box = BoxConstraints(
      minWidth: min?.width ?? base.minWidth,
      minHeight: min?.height ?? base.minHeight,
      maxWidth: max?.width ?? base.maxWidth,
      maxHeight: max?.height ?? base.maxHeight,
    ).normalize();
    if (fixed != null) {
      double held(double asked, double? lo, double? hi) {
        final least = lo ?? 0.0;
        return asked.clamp(least, math.max(least, hi ?? double.infinity));
      }

      if (fixed.width.isFinite) {
        final w = held(fixed.width, min?.width, max?.width);
        box = box.copyWith(minWidth: w, maxWidth: w);
      }
      if (fixed.height.isFinite) {
        final h = held(fixed.height, min?.height, max?.height);
        box = box.copyWith(minHeight: h, maxHeight: h);
      }
    }
    return box;
  }

  /// The constraints for a component that has only the size of its content;
  /// null when these styles have none.
  BoxConstraints? get sizeConstraints =>
      minimumSize == null && maximumSize == null && fixedSize == null
      ? null
      : boxOf(const BoxConstraints());

  /// The shape in these styles: `shape`, else `borderRadius`, else `corners`
  /// with the radii of [theme]; null when there is none.
  OutlinedBorder? outlineIn(BrutalThemeData theme) {
    final shape = this.shape;
    if (shape is OutlinedBorder) return shape;
    final radius = borderRadius;
    if (radius != null) return RoundedRectangleBorder(borderRadius: radius);
    final corners = this.corners;
    return corners == null ? null : theme.cornerScale.borderOf(corners);
  }

  /// [child] with the sizes of these styles ([sizeConstraints]).
  Widget constrain(Widget child) => switch (sizeConstraints) {
    null => child,
    final box => ConstrainedBox(constraints: box, child: child),
  };
}

/// [child] with its tap target: the smallest one of the theme, or the
/// `tapTargetSize` of [layered] where that is larger.
Widget brutalTapTarget(
  BuildContext context,
  RawStyleOf? layered, {
  AlignmentGeometry alignment = AlignmentDirectional.center,
  required Widget child,
}) {
  final asked = layered?.tapTargetSize;
  if (asked == null) {
    return RawTapTargetPadding(alignment: alignment, child: child);
  }
  final floor = RawTapTargets.of(context).sizeOn();
  return RawTapTargetPadding(
    minSize: Size(
      math.max(asked.width, floor.width),
      math.max(asked.height, floor.height),
    ),
    alignment: alignment,
    child: child,
  );
}

/// The height of a control at the user's text size. All controls grow by the
/// same amount, so that a field and a button in one row stay the same height.
double brutalGrownHeight(BuildContext context, double height) =>
    RawControlBox.grownHeight(
      context,
      height,
      BrutalTheme.of(context).textTheme.body,
    );

/// The mouse cursor from the styles of a component for each state; null when
/// none has one.
MouseCursor? brutalCursor(List<RawStyle?> layers) {
  if (layers.every((s) => s?.mouseCursor == null)) return null;
  return WidgetStateMouseCursor.resolveWith(
    (states) =>
        RawStyleOf(layers, states).mouseCursor ??
        (states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click),
  );
}

/// The constraints of a component with the styles in [layered]: at least
/// [minimum] or their `minimumSize`, at most their `maximumSize`, and with
/// their `fixedSize`.
BoxConstraints brutalBox(RawStyleOf layered, Size minimum) => layered.boxOf(
  BoxConstraints(minWidth: minimum.width, minHeight: minimum.height),
);

/// The border around a group, such as a table: [width] wide in [color], filled
/// with [fill], in the [shape] given, else that of the [theme], else square.
Decoration brutalFrame(
  BrutalThemeData theme,
  Color color,
  double width, {
  Color? fill,
  OutlinedBorder? shape,
}) {
  shape ??= theme.shape;
  if (shape == null) {
    return BoxDecoration(
      color: fill,
      border: Border.all(color: color, width: width),
    );
  }
  return ShapeDecoration(
    color: fill,
    shape: shape.copyWith(
      side: width <= 0
          ? BorderSide.none
          : BorderSide(color: color, width: width),
    ),
  );
}

/// Cuts [child] to the shape of a group: [shape], else that of the [theme],
/// else square.
Widget brutalClip(
  BrutalThemeData theme, {
  OutlinedBorder? shape,
  required Widget child,
}) {
  final outline = shape ?? theme.shape;
  if (outline == null) return ClipRect(child: child);
  return Builder(
    builder: (context) => ClipPath(
      clipper: ShapeBorderClipper(
        shape: outline,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
      child: child,
    ),
  );
}

/// The shape of something that is [inset] inside a frame with the shape
/// [outer]: its corners are smaller by as much. Null when [outer] is null.
OutlinedBorder? brutalNestedOutline(
  OutlinedBorder? outer,
  EdgeInsetsGeometry inset,
) => outer == null
    ? null
    : (RawCornerBorder.maybeFrom(outer)?.inset(inset) ?? outer).copyWith(
        side: BorderSide.none,
      );

/// Tells the cells inside a frame how far inside it they are, so that their
/// corners fit those of the frame ([BrutalStyleFace.formCell]).
class BrutalNest extends InheritedWidget {
  /// A frame of the shape [outer] with cells [inset] inside it.
  const BrutalNest({
    super.key,
    required this.outer,
    required this.inset,
    required super.child,
  });

  /// The shape of the frame; null when it is square.
  final OutlinedBorder? outer;

  /// The distance from the edge of the frame to the cells.
  final EdgeInsetsGeometry inset;

  /// The nearest one above [context], or null.
  static BrutalNest? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrutalNest>();

  @override
  bool updateShouldNotify(BrutalNest oldWidget) =>
      oldWidget.outer != outer || oldWidget.inset != inset;
}
