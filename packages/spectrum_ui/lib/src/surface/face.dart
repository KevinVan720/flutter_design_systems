import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../theme/shape.dart';

/// How a [SpectrumSurface] looks: its fill, border, corners, shadow and focus
/// ring.
///
/// {@category Surfaces}
@immutable
class SpectrumFace with Diagnosticable {
  /// A box with [fill].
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

  /// The colour. It can be transparent.
  final Color fill;

  /// A gradient over [fill]; null for none.
  final Gradient? gradient;

  /// The colour of the border; null for none.
  final Color? line;

  /// The width of the border.
  final double lineWidth;

  /// Whether the border is outside the box instead of inside.
  final bool lineOutside;

  /// Whether the border is drawn over the content, as it is for one from a
  /// style.
  final bool isRimmed;

  /// The radius of all corners; [double.infinity] makes round ends.
  final double radius;

  /// A radius for each corner, instead of [radius].
  final BorderRadius? corners;

  /// The height above the page, which gives the shadow.
  final SpectrumElevation elevation;

  /// The shadows, instead of those of [elevation].
  final List<BoxShadow>? shadows;

  /// Whether the focus ring is shown.
  final bool focus;

  /// The space between the box and the focus ring; below 0, the ring is inside
  /// the box.
  final double focusGap;

  /// A copy with the values you give.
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

  /// The rounded box of this face in [rect].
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

  /// Between [a] and [b]. The focus ring appears at once.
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
