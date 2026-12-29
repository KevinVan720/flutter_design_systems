import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How deep the shadow of a piece that floats is.
///
/// {@category Surfaces}
enum OneLift {
  /// It lies on the page.
  none,

  /// A card on a page with a soft colour: a thin shadow just under it.
  slight,

  /// A bar, a round button over the page.
  low,

  /// A menu, a note at the foot of the page.
  high,
}

/// How one piece looks at one moment: a box of one colour with round corners,
/// and the lines round it that say something.
///
/// {@category Surfaces}
@immutable
class OneFace with Diagnosticable {
  /// A face filled with [fill].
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

  /// How far past a quarter circle the corners of a group, a card or a menu run
  /// into their sides.
  static const double running = 0.166;

  /// How much comes [through] a dialog.
  static const double dialogThrough = 0.2;

  /// How much comes [through] the round buttons over a page.
  static const double buttonThrough = 0.31;

  /// How much comes [through] a menu and the bar with an app's places.
  static const double barThrough = 0.05;

  /// Its colour. Its opacity is drawn too.
  final Color fill;

  /// How deep its corners are; half the shorter side at most.
  final double radius;

  /// How much further than a quarter circle the corners reach along the
  /// sides, as a share of [radius]; 0 for a circle.
  final double smooth;

  /// The whole piece's opacity; not that of what stands on it.
  final double opacity;

  /// How much of what lies behind it comes through, blurred and more vivid, 0
  /// to 1; the lever `OneFeel.glass` changes it.
  final double through;

  /// The colour of the line on its edge; null for none.
  final Color? edge;

  /// How wide that line is, inside the edge.
  final double edgeWidth;

  /// The outline of keyboard focus, 0 to 1.
  final double line;

  /// How far that outline stands from the edge; inside it when negative.
  final double lineGap;

  /// Its shadow.
  final OneLift lift;

  /// The line a style puts round the box, in place of [edge]. It lies over what
  /// stands on it.
  final BorderSide? rim;

  /// The shadows a style gives, in place of the look's own. Round a box that lets
  /// its ground through they show round it alone.
  final List<BoxShadow>? shadows;

  /// This with the values given changed.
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
