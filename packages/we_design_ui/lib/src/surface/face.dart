import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How one piece looks at one moment: a flat box, a thin line on its edge or
/// along its foot, what lies over it while it is held, and the line of keyboard
/// focus round it.
///
/// {@category Surfaces}
@immutable
class WeFace with Diagnosticable {
  /// A box filled with [fill].
  const WeFace({
    this.fill = const Color(0x00000000),
    this.veil,
    this.line,
    this.lineWidth = 0.5,
    this.underline,
    this.underlineInset = EdgeInsets.zero,
    this.radius = 8,
    this.corners,
    this.focus = false,
    this.focusGap = 2,
    this.lift = 0,
    this.rim,
    this.shadows,
  });

  /// The colour. Its opacity is drawn too.
  final Color fill;

  /// What lies over the box and over what stands on it, while a finger holds
  /// it or a pointer is over it; none when null.
  final Color? veil;

  /// The colour of the line on its edge; no line when null.
  final Color? line;

  /// How wide that line is, and the one along the foot.
  final double lineWidth;

  /// The colour of a line along its foot; none when null.
  final Color? underline;

  /// How far that line stops before the box's sides.
  final EdgeInsets underlineInset;

  /// The radius of all four corners, half the shorter side at most:
  /// [double.infinity] for round ends.
  final double radius;

  /// Each corner's own radius, in place of [radius]: a part of a group.
  final BorderRadius? corners;

  /// Whether the line of keyboard focus is round it.
  final bool focus;

  /// How far outside the box that line stands; below 0 inside it, for a row
  /// whose neighbours leave no room.
  final double focusGap;

  /// How much of WeUI's one shadow it throws: 1 under what floats over a page,
  /// 2, twice as soft, under a toast.
  final double lift;

  /// The line a style puts round the box, in place of [line]. It lies over what
  /// stands on it.
  final BorderSide? rim;

  /// The shadows a style gives, in place of the look's own. Round a box that lets
  /// its ground through they show round it alone.
  final List<BoxShadow>? shadows;

  /// This with the values given changed.
  WeFace copyWith({
    Color? fill,
    Color? veil,
    Color? line,
    double? lineWidth,
    Color? underline,
    EdgeInsets? underlineInset,
    double? radius,
    BorderRadius? corners,
    bool? focus,
    double? focusGap,
    double? lift,
    BorderSide? rim,
    List<BoxShadow>? shadows,
  }) => WeFace(
    fill: fill ?? this.fill,
    veil: veil ?? this.veil,
    line: line ?? this.line,
    lineWidth: lineWidth ?? this.lineWidth,
    underline: underline ?? this.underline,
    underlineInset: underlineInset ?? this.underlineInset,
    radius: radius ?? this.radius,
    corners: corners ?? this.corners,
    focus: focus ?? this.focus,
    focusGap: focusGap ?? this.focusGap,
    lift: lift ?? this.lift,
    rim: rim ?? this.rim,
    shadows: shadows ?? this.shadows,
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

  /// Between [a] and [b]. The line of focus is there at once.
  static WeFace lerp(WeFace a, WeFace b, double t) {
    if (t <= 0 && a.focus == b.focus) return a;
    if (t >= 1) return b;
    return WeFace(
      fill: Color.lerp(a.fill, b.fill, t)!,
      veil: _colour(a.veil, b.veil, t),
      line: _colour(a.line, b.line, t),
      lineWidth: lerpDouble(a.lineWidth, b.lineWidth, t)!,
      underline: _colour(a.underline, b.underline, t),
      underlineInset: EdgeInsets.lerp(a.underlineInset, b.underlineInset, t)!,
      radius: a.radius.isFinite && b.radius.isFinite
          ? lerpDouble(a.radius, b.radius, t)!
          : b.radius,
      corners: a.corners == null || b.corners == null
          ? b.corners
          : BorderRadius.lerp(a.corners, b.corners, t),
      focus: b.focus,
      focusGap: b.focusGap,
      lift: lerpDouble(a.lift, b.lift, t)!,
      rim: a.rim == null || b.rim == null
          ? b.rim
          : BorderSide.lerp(a.rim!, b.rim!, t),
      shadows: a.shadows == null || b.shadows == null
          ? b.shadows
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
    );
  }

  List<Object?> get _all => [
    fill,
    veil,
    line,
    lineWidth,
    underline,
    underlineInset,
    radius,
    corners,
    focus,
    focusGap,
    lift,
    rim,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeFace &&
          listEquals(other._all, _all) &&
          listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('veil', veil, defaultValue: null))
      ..add(ColorProperty('line', line, defaultValue: null))
      ..add(DiagnosticsProperty<BorderSide>('rim', rim, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(ColorProperty('underline', underline, defaultValue: null))
      ..add(DoubleProperty('radius', radius))
      ..add(FlagProperty('focus', value: focus, ifTrue: 'focus'));
  }
}
