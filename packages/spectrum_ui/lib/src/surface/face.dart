import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../theme/shape.dart';

/// How one piece looks at one moment: a rounded box, the line on its edge, how
/// far it stands over the page and the ring of keyboard focus round it.
///
/// {@category Surfaces}
@immutable
class SpectrumFace with Diagnosticable {
  /// A box filled with [fill].
  const SpectrumFace({
    this.fill = const Color(0x00000000),
    this.gradient,
    this.line,
    this.lineWidth = 1,
    this.lineOutside = false,
    this.radius = 8,
    this.corners,
    this.elevation = SpectrumElevation.none,
    this.focus = false,
    this.focusGap = 2,
  });

  /// The colour. Its opacity is drawn too.
  final Color fill;

  /// Several colours over [fill]; none when null.
  final Gradient? gradient;

  /// The colour of the line on its edge; no line when null.
  final Color? line;

  /// How wide that line is.
  final double lineWidth;

  /// Whether that line is round the box, not in it.
  final bool lineOutside;

  /// The radius of all four corners, half the shorter side at most:
  /// [double.infinity] for round ends.
  final double radius;

  /// Each corner's own radius, in place of [radius]: a tool in a group.
  final BorderRadius? corners;

  /// How far it stands over the page.
  final SpectrumElevation elevation;

  /// Whether the ring of keyboard focus is round it.
  final bool focus;

  /// How far outside the box that ring stands; below 0 inside it, for a row
  /// whose neighbours leave no room.
  final double focusGap;

  /// This with the values given changed.
  SpectrumFace copyWith({
    Color? fill,
    Gradient? gradient,
    Color? line,
    double? lineWidth,
    bool? lineOutside,
    double? radius,
    BorderRadius? corners,
    SpectrumElevation? elevation,
    bool? focus,
    double? focusGap,
  }) => SpectrumFace(
    fill: fill ?? this.fill,
    gradient: gradient ?? this.gradient,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    lineOutside: lineOutside ?? this.lineOutside,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    elevation: elevation ?? this.elevation,
    focus: focus ?? this.focus,
    focusGap: focusGap ?? this.focusGap,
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

  /// Between [a] and [b]. The ring of focus is there at once.
  static SpectrumFace lerp(SpectrumFace a, SpectrumFace b, double t) {
    if (t <= 0 && a.focus == b.focus) return a;
    if (t >= 1) return b;
    final lineless = a.line == null && b.line == null;
    return SpectrumFace(
      fill: Color.lerp(a.fill, b.fill, t)!,
      gradient: Gradient.lerp(a.gradient, b.gradient, t),
      // A line that comes or goes is its own colour from the start.
      line: lineless
          ? null
          : Color.lerp(
              a.line ?? b.line!.withValues(alpha: 0),
              b.line ?? a.line!.withValues(alpha: 0),
              t,
            ),
      lineWidth: lerpDouble(a.lineWidth, b.lineWidth, t)!,
      lineOutside: b.lineOutside,
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      elevation: b.elevation,
      focus: b.focus,
      focusGap: b.focusGap,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumFace &&
          other.fill == fill &&
          other.gradient == gradient &&
          other.line == line &&
          other.lineWidth == lineWidth &&
          other.lineOutside == lineOutside &&
          other.radius == radius &&
          other.corners == corners &&
          other.elevation == elevation &&
          other.focus == focus &&
          other.focusGap == focusGap;

  @override
  int get hashCode => Object.hash(
    fill,
    gradient,
    line,
    lineWidth,
    lineOutside,
    radius,
    corners,
    elevation,
    focus,
    focusGap,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line, defaultValue: null))
      ..add(DoubleProperty('radius', radius))
      ..add(
        EnumProperty<SpectrumElevation>(
          'elevation',
          elevation,
          defaultValue: SpectrumElevation.none,
        ),
      )
      ..add(FlagProperty('focus', value: focus, ifTrue: 'focus'));
  }
}
