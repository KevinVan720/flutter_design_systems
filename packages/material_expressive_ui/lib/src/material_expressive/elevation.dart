/// Shadows, and the surfaces that cast them.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCornerBorder, paintBoxShadow, paintSoftShadow;

import 'color.dart';
import 'component_themes.dart';
import 'parts/corners.dart';
import 'parts/part_style.dart';
import 'internal/tokens/behavior.g.dart';
import 'internal/tokens/keys.g.dart';
import 'motion.dart';
import 'parts/style_side.dart';
import 'shape.dart';
import 'theme.dart';
import 'parts/style_layers.dart';

export 'internal/tokens/keys.g.dart' show ExpressiveElevationLevel;

/// The shadows of a theme, as in `context.expressiveTheme.elevation`.
@immutable
class ExpressiveElevation {
  /// Shadows in the colours of [colors].
  const ExpressiveElevation(this.colors, {this.depth = 1});

  /// The colours.
  final ExpressiveColorScheme colors;

  /// How high the shadows are: 1 as in Material, 0 for none, 2 for twice as
  /// high.
  final double depth;

  /// The height of [level], in logical pixels.
  static double dpOf(ExpressiveElevationLevel level) => level.dp;

  /// The colour of a surface at this height: `surface` with some of
  /// `surfaceTint`.
  Color surfaceAt(double elevationDp) {
    if (elevationDp <= 0) return colors.surface;
    final alpha =
        (ExpressiveHostBehavior.tonalElevationAlphaSlope *
                math.log(elevationDp + 1) +
            ExpressiveHostBehavior.tonalElevationAlphaIntercept) /
        100;
    return Color.alphaBlend(
      colors.surfaceTint.withValues(alpha: alpha),
      colors.surface,
    );
  }

  /// [background] at this height. Only the `surface` colour changes.
  Color tonal(Color background, double elevationDp) =>
      background == colors.surface ? surfaceAt(elevationDp) : background;

  /// The colour of the shadows.
  Color get shadowColor => colors.shadow;

  /// Paints the shadow of [path] at this height. Paint the shape itself over
  /// it.
  ///
  /// [light] is where the light comes from; when null, it is above the window.
  /// Set [clipUnder] when the shape is not opaque, so that no shadow shows
  /// through it.
  void paintShadow(
    Canvas canvas,
    Path path,
    double elevationDp, {
    ExpressiveShadowLight? light,
    bool clipUnder = false,
  }) => _paint(
    canvas,
    path.getBounds(),
    elevationDp,
    (box, color, sigma) => _blurred(canvas, path, box, color, sigma),
    light: light,
    outside: clipUnder ? path : null,
  );

  /// As [paintShadow], for the outline [shape] has on [rect], read in
  /// [textDirection], and without a blur, as [paintSoftShadow] draws it: the
  /// first blur of a visit holds a page in a browser while the engine
  /// compiles what it takes. The package's own surfaces cast theirs so.
  void paintShapeShadow(
    Canvas canvas,
    ShapeBorder shape,
    Rect rect,
    double elevationDp, {
    TextDirection? textDirection,
    ExpressiveShadowLight? light,
    bool clipUnder = false,
  }) {
    if (elevationDp * depth <= 0 || rect.isEmpty) return;
    final round = RawCornerBorder.maybeRRect(
      shape,
      rect,
      textDirection: textDirection,
    );
    final path = round != null && !clipUnder
        ? null
        : shape.getOuterPath(rect, textDirection: textDirection);
    _paint(
      canvas,
      // A circle fills only the middle of an oblong box.
      round?.outerRect ?? path!.getBounds(),
      elevationDp,
      (box, color, sigma) => paintSoftShadow(
        canvas,
        round == null
            ? RRect.fromRectXY(box, 0, 0)
            : _stretched(round.scaleRadii(), box),
        color: color,
        sigma: sigma,
        shape: round == null ? _Stretched(shape, rect.size) : null,
        textDirection: textDirection,
      ),
      light: light,
      outside: clipUnder ? path : null,
    );
  }

  // Both layers of what fills [bounds]: [falloff] paints it stretched to a box,
  // its edge a Gaussian one.
  void _paint(
    Canvas canvas,
    Rect bounds,
    double elevationDp,
    void Function(Rect box, Color color, double sigma) falloff, {
    required ExpressiveShadowLight? light,
    required Path? outside,
  }) {
    if (elevationDp * depth <= 0 || bounds.isEmpty) return;
    if (outside != null) {
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(bounds.inflate(bounds.longestSide + 100 * elevationDp))
            ..addPath(outside, Offset.zero),
        );
    }
    final lit = light ?? ExpressiveShadowLight._fromCanvas(canvas, bounds);
    final z = elevationDp * depth;
    final alpha = shadowColor.a * ExpressiveAndroidShadowModel.falloffPeak;
    // [box] grown about its centre: the Gaussian edge is centred [grow] outside
    // the shape.
    void layer(Rect box, double grow, double sigma, double strength) {
      final color = shadowColor.withValues(alpha: alpha * strength);
      if (color.a <= 0) return;
      falloff(
        Rect.fromCenter(
          center: box.center,
          width: math.max(0, box.width + grow * 2),
          height: math.max(0, box.height + grow * 2),
        ),
        color,
        sigma,
      );
    }

    // Ambient: SkDrawShadowMetrics::AmbientBlurRadius / AmbientRecipAlpha.
    final ambientOutset =
        z *
        ExpressiveAndroidShadowModel.ambientGeomFactor /
        ExpressiveAndroidShadowModel.ambientHeightDivisor;
    final ambientBand =
        ambientOutset *
        (1 +
            z *
                lit.devicePixelRatio /
                ExpressiveAndroidShadowModel.ambientHeightDivisor);
    layer(
      bounds,
      ambientOutset - ExpressiveAndroidShadowModel.falloffCentre * ambientBand,
      ExpressiveAndroidShadowModel.falloffSigma * ambientBand,
      ExpressiveAndroidShadowModel.ambientShadowAlpha,
    );

    // Spot: SkDrawShadowMetrics::GetSpotParams.
    final zRatio = (z / (lit.z - z)).clamp(
      0.0,
      ExpressiveAndroidShadowModel.maxSpotZRatio,
    );
    final scale = (lit.z / (lit.z - z)).clamp(
      1.0,
      ExpressiveAndroidShadowModel.maxSpotScale,
    );
    final penumbra = lit.radius * zRatio;
    final band = penumbra * 2;
    layer(
      (bounds.topLeft * scale - lit.position * zRatio) & (bounds.size * scale),
      penumbra - ExpressiveAndroidShadowModel.falloffCentre * band,
      ExpressiveAndroidShadowModel.falloffSigma * band,
      ExpressiveAndroidShadowModel.spotShadowAlpha,
    );
    if (outside != null) canvas.restore();
  }

  // [path] stretched to [box], its edge blurred by [sigma].
  static void _blurred(
    Canvas canvas,
    Path path,
    Rect box,
    Color color,
    double sigma,
  ) {
    final paint = Paint()..color = color;
    if (sigma > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);
    canvas.drawPath(_onto(path, box), paint);
  }

  // [path], whatever its bounds are, on [box].
  static Path _onto(Path path, Rect box) {
    final from = path.getBounds();
    if (from.isEmpty) return Path();
    final sx = box.width / from.width, sy = box.height / from.height;
    return path.transform(
      _scaleTranslate(
        sx,
        sy,
        box.left - from.left * sx,
        box.top - from.top * sy,
      ),
    );
  }

  // [of] on [box], its corners stretched with it.
  static RRect _stretched(RRect of, Rect box) {
    final sx = box.width / of.width, sy = box.height / of.height;
    Radius corner(Radius r) => Radius.elliptical(r.x * sx, r.y * sy);
    return RRect.fromRectAndCorners(
      box,
      topLeft: corner(of.tlRadius),
      topRight: corner(of.trRadius),
      bottomLeft: corner(of.blRadius),
      bottomRight: corner(of.brRadius),
    );
  }

  static Float64List _scaleTranslate(
    double sx,
    double sy,
    double tx,
    double ty,
  ) => Float64List.fromList(<double>[
    sx, 0, 0, 0, //
    0, sy, 0, 0, //
    0, 0, 1, 0, //
    tx, ty, 0, 1, //
  ]);

  @override
  bool operator ==(Object other) =>
      other is ExpressiveElevation && other.colors == colors;

  @override
  int get hashCode => Object.hash(ExpressiveElevation, colors);
}

/// The numbers behind the shadows, as Android has them.
abstract final class ExpressiveAndroidShadowModel {
  // frameworks/base core/res/res/values/dimens.xml, read from the AVD's
  // framework-res.apk (`aapt2 dump resources`); Theme.Material's
  // ambientShadowAlpha / spotShadowAlpha / lightY / lightZ / lightRadius
  // point at them.

  /// The opacity of the soft shadow all around.
  static const double ambientShadowAlpha = 0.039;

  /// The opacity of the shadow that falls down.
  static const double spotShadowAlpha = 0.19;

  /// The distance of the light from the top of the window.
  static const double lightY = 0;

  /// The height of the light.
  static const double lightZ = 500;

  /// The radius of the light.
  static const double lightRadius = 800;

  // ThreadedRenderer.setLightCenter (framework.jar, `dexdump`): the light
  // sits at (displayWidth / 2 − windowLeft, lightY − windowTop) and its z
  // is lightZ · (min(displayW, displayH) / (450 dp) + 2) / 3.

  /// The window width for which [lightZ] is right.
  static const double lightZReferenceWidth = 450;

  /// How much a wider window raises the light.
  static const double lightZWeight = 2;

  // Skia SkDrawShadowMetrics.h (the model HWUI calls).

  /// How fast the soft shadow spreads with the height.
  static const double ambientHeightDivisor = 128;

  /// How wide the soft shadow is.
  static const double ambientGeomFactor = 64;

  /// The most that the height counts for the falling shadow.
  static const double maxSpotZRatio = 0.95;

  /// The most that the falling shadow grows.
  static const double maxSpotScale = 1.95;

  // Ganesh's shadow falloff (GrShadowRRectOp, SkGaussianColorFilter):
  // exp(−4(1 − t)²) − 0.018 across the band, t from its outer edge; its
  // Gaussian-edge fit 0.982 · Φ((t − 0.577) / 0.212), within 0.029.

  /// The strongest value of the edge.
  static const double falloffPeak = 0.982;

  /// Where the middle of the edge is.
  static const double falloffCentre = 0.577;

  /// How soft the edge is.
  static const double falloffSigma = 0.212;
}

/// Where the light for a shadow comes from.
@immutable
class ExpressiveShadowLight {
  /// A light at [position], [z] above the page.
  const ExpressiveShadowLight({
    required this.position,
    required this.z,
    required this.radius,
    this.devicePixelRatio = 1,
  });

  /// The light above a [window] of this size. [origin] is where the canvas is
  /// in the window.
  factory ExpressiveShadowLight.overWindow(
    Size window, {
    Offset origin = Offset.zero,
    double devicePixelRatio = 1,
  }) {
    final ratio =
        window.shortestSide / ExpressiveAndroidShadowModel.lightZReferenceWidth;
    return ExpressiveShadowLight(
      position:
          Offset(window.width / 2, ExpressiveAndroidShadowModel.lightY) -
          origin,
      z:
          ExpressiveAndroidShadowModel.lightZ *
          (ratio + ExpressiveAndroidShadowModel.lightZWeight) /
          (ExpressiveAndroidShadowModel.lightZWeight + 1),
      radius: ExpressiveAndroidShadowModel.lightRadius,
      devicePixelRatio: devicePixelRatio,
    );
  }

  /// The light for a canvas that doesn't know where it is in the window.
  factory ExpressiveShadowLight._fromCanvas(Canvas canvas, Rect bounds) {
    // Column-major: the translation is the last column's x and y.
    final transform = canvas.getTransform();
    final dx = transform[12];
    final dy = transform[13];
    final origin = Offset(dx, dy);
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) {
      // No window: the light straight above the caster's centre.
      final side = bounds.center.dx + bounds.center.dx;
      return ExpressiveShadowLight.overWindow(Size(side, side));
    }
    return ExpressiveShadowLight.overWindow(
      view.physicalSize / view.devicePixelRatio,
      origin: origin,
      devicePixelRatio: view.devicePixelRatio,
    );
  }

  /// Where the light is.
  final Offset position;

  /// Its height.
  final double z;

  /// Its radius: a larger one makes softer shadows.
  final double radius;

  /// The device pixels for each logical pixel.
  final double devicePixelRatio;

  @override
  bool operator ==(Object other) =>
      other is ExpressiveShadowLight &&
      other.position == position &&
      other.z == z &&
      other.radius == radius &&
      other.devicePixelRatio == devicePixelRatio;

  @override
  int get hashCode => Object.hash(position, z, radius, devicePixelRatio);
}

/// The height of a surface in each state.
@immutable
class ExpressiveStateElevation with Diagnosticable {
  /// A height of [rest], with others for some of the states.
  const ExpressiveStateElevation({
    required this.rest,
    this.pressed,
    this.focused,
    this.hovered,
    this.dragged,
    this.disabled,
  });

  /// The same height in every state.
  const ExpressiveStateElevation.all(ExpressiveElevationLevel level)
    : rest = level,
      pressed = null,
      focused = null,
      hovered = null,
      dragged = null,
      disabled = null;

  /// No shadow in any state.
  static const ExpressiveStateElevation none = ExpressiveStateElevation.all(
    ExpressiveElevationLevel.level0,
  );

  /// The usual height.
  final ExpressiveElevationLevel rest;

  /// The height while pressed; [rest] when null.
  final ExpressiveElevationLevel? pressed;

  /// The height while focused; [rest] when null.
  final ExpressiveElevationLevel? focused;

  /// The height while hovered; [rest] when null.
  final ExpressiveElevationLevel? hovered;

  /// The height while dragged; [rest] when null.
  final ExpressiveElevationLevel? dragged;

  /// The height while disabled; [rest] when null.
  final ExpressiveElevationLevel? disabled;

  /// The height for [states].
  ExpressiveElevationLevel resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return disabled ?? rest;
    if (states.contains(WidgetState.pressed) && pressed != null) {
      return pressed!;
    }
    if (states.contains(WidgetState.dragged) && dragged != null) {
      return dragged!;
    }
    if (states.contains(WidgetState.focused) && focused != null) {
      return focused!;
    }
    if (states.contains(WidgetState.hovered) && hovered != null) {
      return hovered!;
    }
    return rest;
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveStateElevation &&
      other.rest == rest &&
      other.pressed == pressed &&
      other.focused == focused &&
      other.hovered == hovered &&
      other.dragged == dragged &&
      other.disabled == disabled;

  @override
  int get hashCode =>
      Object.hash(rest, pressed, focused, hovered, dragged, disabled);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ExpressiveElevationLevel>('rest', rest))
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'pressed',
          pressed,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'focused',
          focused,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'hovered',
          hovered,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'dragged',
          dragged,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'disabled',
          disabled,
          defaultValue: null,
        ),
      );
  }
}

/// A surface with a colour, a shape, a border and a shadow.
///
/// [contentColor] is the colour of the text and icons in it. A tap on it
/// doesn't reach what is behind.
class ExpressiveSurface extends StatelessWidget {
  /// A surface around [child].
  const ExpressiveSurface({
    required this.child,
    required this.shape,
    required this.color,
    this.contentColor,
    this.style,
    this.componentStyle,
    this.shapeDecorator,
    this.padding,
    this.states = const <WidgetState>{},
    this.side = BorderSide.none,
    this.tonalElevation = ExpressiveElevationLevel.level0,
    this.shadowElevation = ExpressiveElevationLevel.level0,
    this.elevationMotion = ExpressiveMotionKey.defaultEffects,
    this.clipBehavior = Clip.antiAlias,
    this.outerCorners = ExpressiveOuterCorners.all,
    super.key,
  });

  /// Its style, over [componentStyle].
  final ExpressiveComponentThemeData? style;

  /// The style from the theme.
  final ExpressiveComponentThemeData? componentStyle;

  /// Changes the shape of the style, such as adding an arrow to it.
  final ShapeBorder Function(OutlinedBorder)? shapeDecorator;

  /// The space around [child]. The theme's density changes it above and below.
  final EdgeInsetsGeometry? padding;

  /// Its states, for a style that depends on them.
  final Set<WidgetState> states;

  /// The content.
  final Widget child;

  /// The shape.
  final ShapeBorder shape;

  /// The background colour.
  final Color color;

  /// The colour of the text and icons; null keeps the one around it.
  final Color? contentColor;

  /// The border.
  final BorderSide side;

  /// How strongly it is tinted, on top of the surfaces around it.
  final ExpressiveElevationLevel tonalElevation;

  /// The height of the shadow.
  final ExpressiveElevationLevel shadowElevation;

  /// How the shadow moves when [shadowElevation] changes.
  final ExpressiveMotionKey elevationMotion;

  /// How [child] is cut to the shape.
  final Clip clipBehavior;

  /// The corners that a style's `corners` change.
  final ExpressiveOuterCorners outerCorners;

  /// The tint of all surfaces around [context] together, as a height.
  static double absoluteTonalElevationOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_AbsoluteTonalElevation>()
          ?.dp ??
      0;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final styled = (componentStyle ?? const ExpressiveComponentThemeData())
        .layeredUnder(style);
    final supplied = styled.outlineIn(theme, states);
    final own = this.shape;
    final shape = supplied == null
        ? (own is OutlinedBorder
              ? expressiveCornersOver(
                  theme,
                  styled.corners?.resolve(states),
                  own,
                  reach: outerCorners,
                )
              : own)
        : shapeDecorator?.call(supplied) ?? supplied;
    final outline = expressiveStyleOutline(styled.outline, states);
    final side =
        expressiveStyleSide(styled.side, states) ??
        this.side.copyWith(
          // The part's own outline in the theme's stroke; a side the app
          // gives is drawn as given.
          width: theme.lineWidth(this.side.width),
          color: outline,
          style: outline == null ? null : BorderStyle.solid,
        );
    final color = Color.alphaBlend(
      styled.overlayColor?.resolve(states) ?? expressiveTransparent,
      styled.backgroundColor?.resolve(states) ?? this.color,
    );
    final contentColor =
        styled.foregroundColor?.resolve(states) ?? this.contentColor;
    final elevation = ExpressiveElevation(
      _colorsOf(context),
      depth: theme.shapeScheme.depth ?? 1,
    );
    final absolute = absoluteTonalElevationOf(context) + tonalElevation.dp;
    final fill = elevation.tonal(color, absolute);
    Widget content = child;
    final textStyle = styled.textStyle?.resolve(states);
    final iconSize = styled.iconSize?.resolve(states);
    if (textStyle != null) {
      content = DefaultTextStyle.merge(style: textStyle, child: content);
    }
    if (iconSize != null) {
      content = IconTheme.merge(
        data: IconThemeData(size: iconSize),
        child: content,
      );
    }
    final customPadding = styled.padding?.resolve(states);
    final insetShape =
        supplied ??
        (expressiveStyleSide(styled.side, states) != null || outline != null
            ? (shape is OutlinedBorder ? shape : null)
            : null);
    if (padding != null || customPadding != null || insetShape != null) {
      final direction = Directionality.of(context);
      content = Padding(
        padding:
            (customPadding?.resolve(direction) ??
                _keylinePadding(
                  theme.density,
                  (padding ?? EdgeInsets.zero).resolve(direction),
                )) +
            (insetShape?.copyWith(side: side).dimensions.resolve(direction) ??
                EdgeInsets.zero),
        child: content,
      );
    }
    final front = styled.foregroundBuilder;
    if (front != null) {
      final inner = content;
      content = Builder(builder: (context) => front(context, states, inner));
    }
    final sizing = expressiveSizeConstraints(
      styled.minimumSize?.resolve(states),
      styled.maximumSize?.resolve(states),
      styled.fixedSize?.resolve(states),
    );
    final alignment = styled.alignment;
    if (alignment != null ||
        styled.fixedSize != null ||
        styled.maximumSize != null) {
      content = Align(
        alignment: alignment ?? Alignment.center,
        widthFactor: 1,
        heightFactor: 1,
        child: content,
      );
    }
    if (sizing != null) {
      content = ConstrainedBox(constraints: sizing, child: content);
    }
    final glyphs = styled.iconColor?.resolve(states) ?? contentColor;
    if (glyphs != null) {
      content = IconTheme.merge(
        data: IconThemeData(color: glyphs),
        child: content,
      );
    }
    if (contentColor != null) {
      content = DefaultTextStyle.merge(
        style: TextStyle(color: contentColor),
        child: content,
      );
    }
    final behind = styled.backgroundBuilder;
    if (behind != null) {
      final inner = content;
      content = Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Builder(
                builder: (context) => ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: Directionality.maybeOf(context),
                  ),
                  child: behind(context, states, null),
                ),
              ),
            ),
          ),
          inner,
        ],
      );
    }
    final shadows = styled.shadows?.resolve(states);
    return ExpressiveSpringValue(
      value: styled.elevation?.resolve(states) ?? shadowElevation.dp,
      motion: elevationMotion,
      token: styled.motion,
      builder: (context, shadow, child) => _SurfacePaint(
        shape: shape,
        side: side,
        fill: fill,
        elevation: elevation,
        shadowDp: math.max(0, shadow),
        shadows: shadows,
        textDirection: Directionality.maybeOf(context),
        child: child,
      ),
      child: _AbsoluteTonalElevation(
        dp: absolute,
        child: clipBehavior == Clip.none
            ? content
            : ClipPath(
                clipper: ShapeBorderClipper(
                  shape: shape,
                  textDirection: Directionality.maybeOf(context),
                ),
                clipBehavior: clipBehavior,
                child: content,
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'componentStyle',
          componentStyle,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ShapeBorder Function(OutlinedBorder)?>.has(
          'shapeDecorator',
          shapeDecorator,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveOuterCorners>(
          'outerCorners',
          outerCorners,
          defaultValue: ExpressiveOuterCorners.all,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<WidgetState>(
          'states',
          states,
          defaultValue: const <WidgetState>{},
        ),
      )
      ..add(DiagnosticsProperty<ShapeBorder>('shape', shape))
      ..add(ColorProperty('color', color))
      ..add(ColorProperty('contentColor', contentColor, defaultValue: null))
      ..add(
        DiagnosticsProperty<BorderSide>(
          'side',
          side,
          defaultValue: BorderSide.none,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'tonalElevation',
          tonalElevation,
          defaultValue: ExpressiveElevationLevel.level0,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'shadowElevation',
          shadowElevation,
          defaultValue: ExpressiveElevationLevel.level0,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMotionKey>(
          'elevationMotion',
          elevationMotion,
          defaultValue: ExpressiveMotionKey.defaultEffects,
        ),
      )
      ..add(
        DiagnosticsProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.antiAlias,
        ),
      );
  }
}

ExpressiveColorScheme _colorsOf(BuildContext context) =>
    context.expressiveTheme.colors;

class _AbsoluteTonalElevation extends InheritedWidget {
  const _AbsoluteTonalElevation({required this.dp, required super.child});

  final double dp;

  @override
  bool updateShouldNotify(_AbsoluteTonalElevation oldWidget) =>
      dp != oldWidget.dp;
}

/// Paints the shadow, the background and the border.
class _SurfacePaint extends SingleChildRenderObjectWidget {
  const _SurfacePaint({
    required this.shape,
    required this.side,
    required this.fill,
    required this.elevation,
    required this.shadowDp,
    required this.shadows,
    required this.textDirection,
    super.child,
  });

  final ShapeBorder shape;
  final BorderSide side;
  final Color fill;
  final ExpressiveElevation elevation;
  final double shadowDp;
  final List<BoxShadow>? shadows;
  final TextDirection? textDirection;

  @override
  _RenderSurface createRenderObject(BuildContext context) => _RenderSurface(
    shape: shape,
    side: side,
    fill: fill,
    elevation: elevation,
    shadowDp: shadowDp,
    shadows: shadows,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSurface renderObject) {
    renderObject
      ..shape = shape
      ..side = side
      ..fill = fill
      ..elevation = elevation
      ..shadowDp = shadowDp
      ..shadows = shadows
      ..textDirection = textDirection;
  }
}

class _RenderSurface extends RenderProxyBox {
  _RenderSurface({
    required this._shape,
    required this._side,
    required this._fill,
    required this._elevation,
    required this._shadowDp,
    required this._shadows,
    required this._textDirection,
  });

  List<BoxShadow>? _shadows;
  set shadows(List<BoxShadow>? value) {
    if (listEquals(value, _shadows)) return;
    _shadows = value;
    markNeedsPaint();
  }

  ShapeBorder _shape;
  set shape(ShapeBorder value) {
    if (value == _shape) return;
    _shape = value;
    markNeedsPaint();
  }

  BorderSide _side;
  set side(BorderSide value) {
    if (value == _side) return;
    _side = value;
    markNeedsPaint();
  }

  Color _fill;
  set fill(Color value) {
    if (value == _fill) return;
    _fill = value;
    markNeedsPaint();
  }

  ExpressiveElevation _elevation;
  set elevation(ExpressiveElevation value) {
    if (value == _elevation) return;
    _elevation = value;
    markNeedsPaint();
  }

  double _shadowDp;
  set shadowDp(double value) {
    if (value == _shadowDp) return;
    _shadowDp = value;
    markNeedsPaint();
  }

  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// The light for this surface; null outside a window.
  ExpressiveShadowLight? _light(Offset offset) {
    final root = owner?.rootNode;
    if (root is! RenderView) return null;
    return ExpressiveShadowLight.overWindow(
      root.size,
      origin: localToGlobal(Offset.zero) - offset,
      devicePixelRatio: root.configuration.devicePixelRatio,
    );
  }

  /// A surface takes every tap on it, so that none reaches what is behind.
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final rect = offset & size;
    final path = _shape.getOuterPath(rect, textDirection: _textDirection);
    final shadows = _shadows;
    if (shadows != null) {
      // A style's own shadows, drawn as given, as ShapeDecoration draws them.
      for (final shadow in shadows) {
        paintBoxShadow(
          canvas,
          RRect.fromRectXY(rect.inflate(shadow.spreadRadius), 0, 0),
          shadow,
          shape: _shape,
          textDirection: _textDirection,
        );
      }
    } else if (_shadowDp > 0) {
      _elevation.paintShapeShadow(
        canvas,
        _shape,
        rect,
        _shadowDp,
        textDirection: _textDirection,
        light: _light(offset),
        clipUnder: _fill.a < 1,
      );
    }
    canvas.drawPath(path, Paint()..color = _fill);
    if (_side.style != BorderStyle.none && _side.width > 0) {
      final shape = _shape;
      final outlined = shape is OutlinedBorder
          ? shape.copyWith(side: _side)
          : shape;
      outlined.paint(canvas, rect, textDirection: _textDirection);
    }
    super.paint(context, offset);
  }
}

/// [own] with more or less space above and below for [density]. The sides stay.
EdgeInsets _keylinePadding(ExpressiveDensity density, EdgeInsets own) =>
    density.padding(own).copyWith(left: own.left, right: own.right);

// The outline [shape] has at [size], stretched to fill any other box: a shadow is
// its caster's outline grown about the middle, not laid out anew.
@immutable
class _Stretched extends ShapeBorder {
  _Stretched(this.shape, Size size)
    : size = Size(_even(size.width), _even(size.height));

  final ShapeBorder shape;
  final Size size;

  // Where it lies on a page leaves less than this in a size.
  static double _even(double side) => (side * 1024).round() / 1024;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      ExpressiveElevation._onto(
        shape.getOuterPath(Offset.zero & size, textDirection: textDirection),
        rect,
      );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _Stretched && other.shape == shape && other.size == size;

  @override
  int get hashCode => Object.hash(shape, size);
}
