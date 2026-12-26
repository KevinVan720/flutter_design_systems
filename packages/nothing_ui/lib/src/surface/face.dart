import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How one piece looks at one moment: a rounded box, the line on its edge and
/// the ring of keyboard focus round it.
///
/// {@category Surfaces}
@immutable
class NothingFace with Diagnosticable {
  /// A box filled with [fill].
  const NothingFace({
    required this.fill,
    this.line,
    this.lineWidth = 1,
    this.underline,
    this.radius = 16,
    this.corners,
    this.opacity = 1,
    this.focus = 0,
    this.focusGap = 2,
    this.lift = 0,
  });

  /// The colour. Its opacity is drawn too.
  final Color fill;

  /// The colour of the line on its edge; no line when null.
  final Color? line;

  /// How wide that line is.
  final double lineWidth;

  /// The colour of a line of 2 along its foot; none when null.
  final Color? underline;

  /// The radius of all four corners, half the shorter side at most:
  /// [double.infinity] for round ends.
  final double radius;

  /// Each corner's own radius, in place of [radius]: a row in a group.
  final BorderRadius? corners;

  /// The box's opacity, its line's too.
  final double opacity;

  /// The ring of keyboard focus, 0 to 1.
  final double focus;

  /// How far outside the box that ring stands; below 0 inside it, for a row
  /// whose neighbours leave no room.
  final double focusGap;

  /// How far it stands over the page (a menu), in logical pixels: the blur of
  /// its shadow.
  final double lift;

  /// This with the values given changed.
  NothingFace copyWith({
    Color? fill,
    Color? line,
    double? lineWidth,
    Color? underline,
    double? radius,
    BorderRadius? corners,
    double? opacity,
    double? focus,
    double? focusGap,
    double? lift,
  }) => NothingFace(
    fill: fill ?? this.fill,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    underline: underline ?? this.underline,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    opacity: opacity ?? this.opacity,
    focus: focus ?? this.focus,
    focusGap: focusGap ?? this.focusGap,
    lift: lift ?? this.lift,
  );

  /// The box of this face in [rect].
  RRect boxIn(Rect rect) {
    final most = rect.shortestSide / 2;
    final own = corners;
    if (own == null) {
      return RRect.fromRectAndRadius(
        rect,
        Radius.circular(radius < most ? radius : most),
      );
    }
    return own.toRRect(rect).scaleRadii();
  }

  /// Between [a] and [b].
  static NothingFace lerp(NothingFace a, NothingFace b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    return NothingFace(
      fill: Color.lerp(a.fill, b.fill, t)!,
      line: Color.lerp(a.line, b.line, t),
      lineWidth: lerpDouble(a.lineWidth, b.lineWidth, t)!,
      underline: Color.lerp(a.underline, b.underline, t),
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      opacity: lerpDouble(a.opacity, b.opacity, t)!,
      focus: lerpDouble(a.focus, b.focus, t)!,
      focusGap: b.focusGap,
      lift: lerpDouble(a.lift, b.lift, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NothingFace &&
      other.fill == fill &&
      other.line == line &&
      other.lineWidth == lineWidth &&
      other.underline == underline &&
      other.radius == radius &&
      other.corners == corners &&
      other.opacity == opacity &&
      other.focus == focus &&
      other.focusGap == focusGap &&
      other.lift == lift;

  @override
  int get hashCode => Object.hash(
    fill,
    line,
    lineWidth,
    underline,
    radius,
    corners,
    opacity,
    focus,
    focusGap,
    lift,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line, defaultValue: null))
      ..add(ColorProperty('underline', underline, defaultValue: null))
      ..add(DoubleProperty('radius', radius))
      ..add(
        DiagnosticsProperty<BorderRadius>(
          'corners',
          corners,
          defaultValue: null,
        ),
      );
  }
}
