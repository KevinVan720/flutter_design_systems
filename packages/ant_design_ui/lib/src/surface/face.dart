import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How one piece looks at one moment: a rounded box, the line on its edge, its
/// shadow, and what shows a press, a cursor or the keyboard's focus.
///
/// {@category Surfaces}
@immutable
class AntFace with Diagnosticable {
  /// A box filled with [fill].
  const AntFace({
    this.fill = const Color(0x00000000),
    this.line,
    this.lineWidth = 1,
    this.isRimmed = false,
    this.dashed = false,
    this.radius = 6,
    this.corners,
    this.shadows = const [],
    this.glow,
    this.veil,
    this.focus = false,
    this.focusGap = 1,
  });

  /// The colour. Its opacity is drawn too.
  final Color fill;

  /// The colour of the line on its edge; no line when null.
  final Color? line;

  /// How wide that line is.
  final double lineWidth;

  /// Whether [line] and [shadows] come from a style: the line then lies over what
  /// is on the face, and the shadows show round it, not through it.
  final bool isRimmed;

  /// Whether that line is made of dashes.
  final bool dashed;

  /// The radius of all four corners, half the shorter side at most:
  /// [double.infinity] for round ends.
  final double radius;

  /// Each corner's own radius, in place of [radius]: a piece in a group.
  final BorderRadius? corners;

  /// Its shadows.
  final List<BoxShadow> shadows;

  /// The colour of the band 2 wide round a field that is typed in; none when
  /// null.
  final Color? glow;

  /// What lies over it, its line too, while a finger holds it; none when null.
  final Color? veil;

  /// Whether the ring of keyboard focus is round it.
  final bool focus;

  /// How far outside the box that ring stands; below 0 inside it, for a row
  /// whose neighbours leave no room.
  final double focusGap;

  /// This with the values given changed.
  AntFace copyWith({
    Color? fill,
    Color? line,
    double? lineWidth,
    bool? isRimmed,
    bool? dashed,
    double? radius,
    BorderRadius? corners,
    List<BoxShadow>? shadows,
    Color? glow,
    Color? veil,
    bool? focus,
    double? focusGap,
  }) => AntFace(
    fill: fill ?? this.fill,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    isRimmed: isRimmed ?? this.isRimmed,
    dashed: dashed ?? this.dashed,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    shadows: shadows ?? this.shadows,
    glow: glow ?? this.glow,
    veil: veil ?? this.veil,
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

  static Color? _colour(Color? a, Color? b, double t) => a == null && b == null
      ? null
      : Color.lerp(
          // One that comes or goes is its own colour from the start.
          a ?? b!.withValues(alpha: 0),
          b ?? a!.withValues(alpha: 0),
          t,
        );

  /// Between [a] and [b]. The ring of focus is there at once.
  static AntFace lerp(AntFace a, AntFace b, double t) {
    if (t <= 0 && a.focus == b.focus) return a;
    if (t >= 1) return b;
    return AntFace(
      fill: Color.lerp(a.fill, b.fill, t)!,
      line: _colour(a.line, b.line, t),
      lineWidth: lerpDouble(a.lineWidth, b.lineWidth, t)!,
      isRimmed: b.isRimmed,
      dashed: b.dashed,
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t)!,
      glow: _colour(a.glow, b.glow, t),
      veil: b.veil,
      focus: b.focus,
      focusGap: b.focusGap,
    );
  }

  List<Object?> get _all => [
    fill,
    line,
    lineWidth,
    isRimmed,
    dashed,
    radius,
    corners,
    glow,
    veil,
    focus,
    focusGap,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntFace &&
          listEquals(other._all, _all) &&
          listEquals(other.shadows, shadows);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(_all), Object.hashAll(shadows));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line, defaultValue: null))
      ..add(DoubleProperty('radius', radius))
      ..add(FlagProperty('focus', value: focus, ifTrue: 'focus'));
  }
}
