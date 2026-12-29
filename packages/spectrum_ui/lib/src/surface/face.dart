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
    this.isRimmed = false,
    this.radius = 8,
    this.corners,
    this.elevation = SpectrumElevation.none,
    this.shadows,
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

  /// Whether [line] comes from a style: it then lies over what is on the face.
  final bool isRimmed;

  /// The radius of all four corners, half the shorter side at most:
  /// [double.infinity] for round ends.
  final double radius;

  /// Each corner's own radius, in place of [radius]: a tool in a group.
  final BorderRadius? corners;

  /// How far it stands over the page.
  final SpectrumElevation elevation;

  /// Shadows in place of those of [elevation], drawn as given. They show round
  /// the face, not through it.
  final List<BoxShadow>? shadows;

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
    bool? isRimmed,
    double? radius,
    BorderRadius? corners,
    SpectrumElevation? elevation,
    List<BoxShadow>? shadows,
    bool? focus,
    double? focusGap,
  }) => SpectrumFace(
    fill: fill ?? this.fill,
    gradient: gradient ?? this.gradient,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    lineOutside: lineOutside ?? this.lineOutside,
    isRimmed: isRimmed ?? this.isRimmed,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    elevation: elevation ?? this.elevation,
    shadows: shadows ?? this.shadows,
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
      isRimmed: b.isRimmed,
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      elevation: b.elevation,
      shadows: a.shadows == null && b.shadows == null
          ? null
          : BoxShadow.lerpList(a.shadows ?? const [], b.shadows ?? const [], t),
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
          other.isRimmed == isRimmed &&
          other.radius == radius &&
          other.corners == corners &&
          other.elevation == elevation &&
          listEquals(other.shadows, shadows) &&
          other.focus == focus &&
          other.focusGap == focusGap;

  @override
  int get hashCode => Object.hash(
    fill,
    gradient,
    line,
    lineWidth,
    lineOutside,
    isRimmed,
    radius,
    corners,
    elevation,
    shadows == null ? null : Object.hashAll(shadows!),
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
