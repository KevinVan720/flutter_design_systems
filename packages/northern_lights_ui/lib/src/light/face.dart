import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'lights.dart';

/// Light at one edge of a surface, with colours above it, as of a button that
/// is on.
///
/// {@category Light}
@immutable
class AuroraFlare with Diagnosticable {
  /// Light at an edge, as wide as [width] of the surface and [height] high.
  const AuroraFlare({
    this.strength = 1,
    this.width = 0.62,
    this.height,
    this.at = AlignmentDirectional.center,
    this.fromTop = false,
    this.curtain = 0,
    this.fold = 0.2,
    this.shift = 0,
    this.white = 1,
    this.maxWidth,
    this.followsPointer = false,
  }) : followsEnd = false;

  /// Light that follows the end of a bar, as in a progress bar.
  const AuroraFlare.behindEnd({this.strength = 1})
    : width = 1,
      height = null,
      at = AlignmentDirectional.center,
      fromTop = false,
      curtain = 0,
      fold = 0,
      shift = 0,
      white = 0,
      maxWidth = null,
      followsPointer = false,
      followsEnd = true;

  /// How strong it is, from 0 to 1.
  final double strength;

  /// How much of the surface's width it takes, from 0 to 1.
  final double width;

  /// How high it is; null is 0.62 of the surface's height, up to 64.
  final double? height;

  /// Where its middle is across the surface.
  final AlignmentGeometry at;

  /// Whether it is at the top edge, and not at the bottom one.
  final bool fromTop;

  /// How high above the edge the colours of a curtain start; 0 for no curtain.
  final double curtain;

  /// How much of its height moves while the surface is running.
  final double fold;

  /// Which of the eight colours it starts with.
  final int shift;

  /// How white its line is in the middle, from 0 to 1.
  final double white;

  /// Its greatest width; null for no limit.
  final double? maxWidth;

  /// Whether it grows under the mouse and moves toward it.
  final bool followsPointer;

  /// Whether its colours follow the end of a bar.
  final bool followsEnd;

  /// A copy with the given values replaced.
  AuroraFlare copyWith({
    double? strength,
    double? width,
    double? height,
    AlignmentGeometry? at,
    bool? fromTop,
    double? curtain,
    double? fold,
    int? shift,
    double? white,
    double? maxWidth,
    bool? followsPointer,
  }) => followsEnd
      ? AuroraFlare.behindEnd(strength: strength ?? this.strength)
      : AuroraFlare(
          strength: strength ?? this.strength,
          width: width ?? this.width,
          height: height ?? this.height,
          at: at ?? this.at,
          fromTop: fromTop ?? this.fromTop,
          curtain: curtain ?? this.curtain,
          fold: fold ?? this.fold,
          shift: shift ?? this.shift,
          white: white ?? this.white,
          maxWidth: maxWidth ?? this.maxWidth,
          followsPointer: followsPointer ?? this.followsPointer,
        );

  @override
  bool operator ==(Object other) =>
      other is AuroraFlare &&
      other.strength == strength &&
      other.width == width &&
      other.height == height &&
      other.at == at &&
      other.fromTop == fromTop &&
      other.curtain == curtain &&
      other.fold == fold &&
      other.shift == shift &&
      other.white == white &&
      other.maxWidth == maxWidth &&
      other.followsPointer == followsPointer &&
      other.followsEnd == followsEnd;

  @override
  int get hashCode => Object.hash(
    strength,
    width,
    height,
    at,
    fromTop,
    curtain,
    fold,
    shift,
    white,
    maxWidth,
    followsPointer,
    followsEnd,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('strength', strength, defaultValue: 1))
      ..add(DoubleProperty('width', width, defaultValue: 0.62))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('curtain', curtain, defaultValue: 0));
  }
}

/// How an [AuroraSurface] looks: its background, its outline, its corners and
/// its light.
///
/// {@category Light}
@immutable
class AuroraFace with Diagnosticable {
  /// A surface with the background [fill].
  const AuroraFace({
    required this.fill,
    this.hairline = 0.055,
    this.radius = 19,
    this.opacity = 1,
    this.flare,
    this.reach = 1,
    this.open = 0,
    this.line = 0,
    this.lift = 0,
    this.lights,
    this.edge,
    this.bare = false,
    this.rim,
    this.shadows,
  });

  /// The background colour.
  final Color fill;

  /// Whether the light is drawn without the background, as for a link.
  final bool bare;

  /// How much the outline differs from [fill]: it is lighter in dark mode and
  /// darker in light mode.
  final double hairline;

  /// The radius of the corners, at most half of the shorter side.
  final double radius;

  /// The opacity of the whole surface.
  final double opacity;

  /// The light at one edge; null for none.
  final AuroraFlare? flare;

  /// How much of the edge is lit while it is hovered or pressed: 1 as for a
  /// button, 0 for nothing.
  final double reach;

  /// How much of the whole edge is always lit, from 0 to 1.
  final double open;

  /// How strong the line of the keyboard focus is, from 0 to 1.
  final double line;

  /// How large its shadow is, for a surface above the page, such as a menu.
  final double lift;

  /// Its colours; null takes the theme's.
  final AuroraLights? lights;

  /// The colour of the outline while it isn't lit, such as red for an error;
  /// null draws the [hairline].
  final Color? edge;

  /// A border in place of the [hairline]; an [edge] sets its colour.
  final BorderSide? rim;

  /// The shadows, in place of the one from [lift].
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
  AuroraFace copyWith({
    Color? fill,
    double? hairline,
    double? radius,
    double? opacity,
    AuroraFlare? flare,
    double? reach,
    double? open,
    double? line,
    double? lift,
    AuroraLights? lights,
    Color? edge,
    bool? bare,
    BorderSide? rim,
    List<BoxShadow>? shadows,
  }) => AuroraFace(
    fill: fill ?? this.fill,
    hairline: hairline ?? this.hairline,
    radius: radius ?? this.radius,
    opacity: opacity ?? this.opacity,
    flare: flare ?? this.flare,
    reach: reach ?? this.reach,
    open: open ?? this.open,
    line: line ?? this.line,
    lift: lift ?? this.lift,
    lights: lights ?? this.lights,
    edge: edge ?? this.edge,
    bare: bare ?? this.bare,
    rim: rim ?? this.rim,
    shadows: shadows ?? this.shadows,
  );

  /// A copy without its [flare].
  AuroraFace unlit() => AuroraFace(
    fill: fill,
    hairline: hairline,
    radius: radius,
    opacity: opacity,
    reach: reach,
    open: open,
    line: line,
    lift: lift,
    lights: lights,
    edge: edge,
    bare: bare,
    rim: rim,
    shadows: shadows,
  );

  /// Between [a] and [b] at [t]. The [flare] changes at the middle.
  static AuroraFace lerp(AuroraFace a, AuroraFace b, double t) => AuroraFace(
    fill: Color.lerp(a.fill, b.fill, t)!,
    hairline: lerpDouble(a.hairline, b.hairline, t)!,
    radius: lerpDouble(a.radius, b.radius, t)!,
    opacity: lerpDouble(a.opacity, b.opacity, t)!,
    flare: t < 0.5 ? a.flare : b.flare,
    reach: lerpDouble(a.reach, b.reach, t)!,
    open: lerpDouble(a.open, b.open, t)!,
    line: lerpDouble(a.line, b.line, t)!,
    lift: lerpDouble(a.lift, b.lift, t)!,
    lights: t < 0.5 ? a.lights : b.lights,
    edge: t < 0.5 ? a.edge : b.edge,
    bare: t < 0.5 ? a.bare : b.bare,
    rim: switch ((a.rim, b.rim)) {
      (final from?, final to?) => BorderSide.lerp(from, to, t),
      _ => t < 0.5 ? a.rim : b.rim,
    },
    shadows: a.shadows == null || b.shadows == null
        ? (t < 0.5 ? a.shadows : b.shadows)
        : BoxShadow.lerpList(a.shadows, b.shadows, t),
  );

  @override
  bool operator ==(Object other) =>
      other is AuroraFace &&
      other.fill == fill &&
      other.hairline == hairline &&
      other.radius == radius &&
      other.opacity == opacity &&
      other.flare == flare &&
      other.reach == reach &&
      other.open == open &&
      other.line == line &&
      other.lift == lift &&
      other.lights == lights &&
      other.edge == edge &&
      other.bare == bare &&
      other.rim == rim &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    hairline,
    radius,
    opacity,
    flare,
    reach,
    open,
    line,
    lift,
    lights,
    edge,
    bare,
    rim,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(DoubleProperty('hairline', hairline))
      ..add(DoubleProperty('radius', radius))
      ..add(DiagnosticsProperty<AuroraFlare>('flare', flare))
      ..add(FlagProperty('bare', value: bare, ifTrue: 'bare'))
      ..add(DiagnosticsProperty<BorderSide>('rim', rim, defaultValue: null))
      ..add(
        IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null),
      );
  }
}
