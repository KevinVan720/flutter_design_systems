import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'lights.dart';

/// Light that rises from one side of a piece: a bright line on its edge and
/// the colours above it.
///
/// {@category Light}
@immutable
class AuroraFlare with Diagnosticable {
  /// A flare across [width] of the piece, [height] high.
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

  /// The colours of a value drawn along its bar: they follow its end.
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

  /// How strong it is, 0 to 1.
  final double strength;

  /// How much of the piece's width it takes, 0 to 1.
  final double width;

  /// How high the colours rise, in logical pixels; null: 0.62 of the piece's
  /// height, 64 at most.
  final double? height;

  /// Where its middle stands across the piece.
  final AlignmentGeometry at;

  /// Whether it hangs from the upper edge (under a menu's button, at the top
  /// of a column) rather than rising from the lower one.
  final bool fromTop;

  /// How high the uneven hem of a curtain hangs over the edge, in logical
  /// pixels: the colours rise from it. 0 for no curtain.
  final double curtain;

  /// How much of its height moves while the piece runs.
  final double fold;

  /// Which of the eight colours it begins with.
  final int shift;

  /// How white its line is in the middle, 0 to 1.
  final double white;

  /// The most it takes of a wide piece, in logical pixels.
  final double? maxWidth;

  /// Whether it grows under a pointer and moves toward it, as the main
  /// button's does.
  final bool followsPointer;

  /// Whether its colours follow the end of a bar.
  final bool followsEnd;

  /// This with the values given changed.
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

/// How one piece looks at one moment: a rounded box in a neutral grey, its
/// hairline, and what of its light shows.
///
/// {@category Light}
@immutable
class AuroraFace with Diagnosticable {
  /// A face filled with [fill].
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

  /// The grey. Its opacity is drawn too.
  final Color fill;

  /// Whether its light lies on what is behind the piece, with no [fill] under
  /// it: words with a line of light, as a link's.
  final bool bare;

  /// How much the 1 px line on its edge stands out from [fill]: lighter in
  /// the dark look, darker in the light one.
  final double hairline;

  /// The corner radius; half the shorter side at most.
  final double radius;

  /// The whole piece's opacity.
  final double opacity;

  /// The light it is lit with, or null when it is grey.
  final AuroraFlare? flare;

  /// How far the edge opens under a pointer and a press: 1 as a button does,
  /// 0 not at all.
  final double reach;

  /// How far the whole edge is open, whatever happens: 0 for a piece at rest.
  final double open;

  /// The white line of keyboard focus, 0 to 1.
  final double line;

  /// How far it stands over the page (a menu, a dialog, a toast), in logical
  /// pixels: the blur of its shadow.
  final double lift;

  /// Its colours, in place of the theme's.
  final AuroraLights? lights;

  /// The colour of the 1 px line while the piece is not lit, where a colour
  /// says something (what is wrong); null draws the [hairline].
  final Color? edge;

  /// The line a style puts round the box, in place of the [hairline]. Its light
  /// lies over it, and an [edge] colours it.
  final BorderSide? rim;

  /// The shadows a style gives, in place of the one its [lift] has. Round a box
  /// that lets its ground through they show round it alone.
  final List<BoxShadow>? shadows;

  /// This with the values given changed.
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

  /// This without its flare.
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

  /// Between [a] and [b]; the flare changes at the middle.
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
