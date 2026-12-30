import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How strong the shadow of a surface is.
///
/// {@category Surfaces}
enum OneLift {
  /// No shadow, for what is on the page.
  none,

  /// For a card on a page with a `OneGlow`.
  slight,

  /// For a bar and a round button above the page.
  low,

  /// For a menu and a toast.
  high,
}

/// How a [OneSurface] looks: its background, its outline, its corners and its
/// focus ring.
///
/// {@category Surfaces}
@immutable
class OneFace with Diagnosticable {
  /// A surface with the background [fill].
  const OneFace({
    required this.fill,
    this.radius = 26,
    this.smooth = 0,
    this.opacity = 1,
    this.through = 0,
    this.edge,
    this.edgeWidth = 0,
    this.line = 0,
    this.lineGap = 2,
    this.lift = OneLift.none,
    this.rim,
    this.shadows,
  });

  /// The [smooth] of a group, a card or a menu.
  static const double running = 0.166;

  /// The [through] of a dialog.
  static const double dialogThrough = 0.2;

  /// The [through] of the round buttons above a page.
  static const double buttonThrough = 0.31;

  /// The [through] of a menu and of the navigation bar.
  static const double barThrough = 0.05;

  /// The background colour.
  final Color fill;

  /// The radius of the corners, at most half of the shorter side.
  final double radius;

  /// How much longer than a quarter circle the corners are, as a share of
  /// [radius]; 0 is a quarter circle.
  final double smooth;

  /// The opacity of the whole surface.
  final double opacity;

  /// How much of what is behind it shows through, blurred, from 0 to 1.
  /// `OneFeel.glass` changes it.
  final double through;

  /// The colour of the outline; null for none.
  final Color? edge;

  /// The width of the outline, which is inside the box.
  final double edgeWidth;

  /// How much of the focus ring is shown, from 0 to 1.
  final double line;

  /// The distance from the box to the focus ring; a negative one is inside.
  final double lineGap;

  /// Its shadow.
  final OneLift lift;

  /// The border of a style, in place of the [edge]. It is drawn above what is
  /// on the surface.
  final BorderSide? rim;

  /// The shadows, in place of the one from [lift].
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
  OneFace copyWith({
    Color? fill,
    double? radius,
    double? smooth,
    double? opacity,
    double? through,
    Color? edge,
    double? edgeWidth,
    double? line,
    double? lineGap,
    OneLift? lift,
    BorderSide? rim,
    List<BoxShadow>? shadows,
  }) => OneFace(
    fill: fill ?? this.fill,
    radius: radius ?? this.radius,
    smooth: smooth ?? this.smooth,
    opacity: opacity ?? this.opacity,
    through: through ?? this.through,
    edge: edge ?? this.edge,
    edgeWidth: edgeWidth ?? this.edgeWidth,
    line: line ?? this.line,
    lineGap: lineGap ?? this.lineGap,
    lift: lift ?? this.lift,
    rim: rim ?? this.rim,
    shadows: shadows ?? this.shadows,
  );

  @override
  bool operator ==(Object other) =>
      other is OneFace &&
      other.fill == fill &&
      other.radius == radius &&
      other.smooth == smooth &&
      other.opacity == opacity &&
      other.through == through &&
      other.edge == edge &&
      other.edgeWidth == edgeWidth &&
      other.line == line &&
      other.lineGap == lineGap &&
      other.lift == lift &&
      other.rim == rim &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    radius,
    smooth,
    opacity,
    through,
    edge,
    edgeWidth,
    line,
    lineGap,
    lift,
    rim,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(DoubleProperty('radius', radius))
      ..add(DoubleProperty('smooth', smooth, defaultValue: 0))
      ..add(DoubleProperty('opacity', opacity, defaultValue: 1))
      ..add(DoubleProperty('through', through, defaultValue: 0))
      ..add(ColorProperty('edge', edge, defaultValue: null))
      ..add(DiagnosticsProperty<BorderSide>('rim', rim, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(EnumProperty<OneLift>('lift', lift));
  }
}
