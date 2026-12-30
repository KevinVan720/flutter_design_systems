import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How a [WeSurface] looks: its colour, border, corners, shadow and focus ring.
///
/// {@category Surfaces}
@immutable
class WeFace with Diagnosticable {
  /// A box with [fill].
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

  /// The colour. It can be transparent.
  final Color fill;

  /// A colour over the box and its content, such as while it is pressed; null
  /// for none.
  final Color? veil;

  /// The colour of the border; null for none.
  final Color? line;

  /// The width of the border and of the [underline].
  final double lineWidth;

  /// The colour of a line along the bottom; null for none.
  final Color? underline;

  /// The space between that line and the sides of the box.
  final EdgeInsets underlineInset;

  /// The radius of all corners; [double.infinity] makes round ends.
  final double radius;

  /// A radius for each corner, instead of [radius].
  final BorderRadius? corners;

  /// Whether the focus ring is shown.
  final bool focus;

  /// The space between the box and the focus ring; below 0, the ring is inside
  /// the box.
  final double focusGap;

  /// The strength of the shadow: 0 for none, 1 for something over the page, 2
  /// for a toast.
  final double lift;

  /// The border from a style, instead of [line]. It is drawn over the content.
  final BorderSide? rim;

  /// The shadows, instead of that of [lift].
  final List<BoxShadow>? shadows;

  /// A copy with the values you give.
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

  static Color? _colour(Color? a, Color? b, double t) => a == null && b == null
      ? null
      : Color.lerp(
          // One that comes or goes is its own colour from the start.
          a ?? b!.withValues(alpha: 0),
          b ?? a!.withValues(alpha: 0),
          t,
        );

  /// Between [a] and [b]. The focus ring appears at once.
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
