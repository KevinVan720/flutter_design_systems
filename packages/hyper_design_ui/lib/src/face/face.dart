import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How strong the shadow of a surface is.
///
/// {@category Surfaces}
enum HyperLift {
  /// No shadow, for what is on the page.
  none,

  /// For a bar and a round button.
  low,

  /// For a menu and a toast.
  high,

  /// For a dialog and a sheet. They have no shadow, because the page behind
  /// them is dimmed.
  modal,
}

/// What a surface is made of.
///
/// {@category Surfaces}
enum HyperMaterial {
  /// One colour.
  solid,

  /// One colour on a plain page, and glass on a page with a `HyperBackdrop`.
  card,

  /// Glass: what is behind it shows through, blurred. The opacity of the colour
  /// says how much of that is covered.
  glass,
}

/// How a [HyperSurface] looks: its background, its outline, its corners and its
/// focus ring.
///
/// {@category Surfaces}
@immutable
class HyperFace with Diagnosticable {
  /// A surface with the background [fill].
  const HyperFace({
    required this.fill,
    this.material = HyperMaterial.solid,
    this.radius = 20,
    this.smooth = 0,
    this.opacity = 1,
    this.edge,
    this.edgeWidth = 0,
    this.line = 0,
    this.lineGap = 2.5,
    this.lift = HyperLift.none,
    this.glow,
    this.rim,
    this.shadows,
  });

  /// The [smooth] of a button and a field.
  static const double soft = 0.16;

  /// The [smooth] of a dialog.
  static const double softer = 0.28;

  /// The background colour.
  final Color fill;

  /// What it is made of.
  final HyperMaterial material;

  /// The radius of the corners, at most half of the shorter side.
  final double radius;

  /// How much longer than a quarter circle the corners are, as a share of
  /// [radius]; 0 is a quarter circle.
  final double smooth;

  /// The opacity of the whole surface.
  final double opacity;

  /// The colour of the outline; null for none.
  final Color? edge;

  /// The width of the outline, which is inside the box.
  final double edgeWidth;

  /// How much of the focus ring is shown, from 0 to 1.
  final double line;

  /// The distance from the box to the focus ring; a negative one is inside.
  final double lineGap;

  /// Its shadow.
  final HyperLift lift;

  /// The colour of the shadow, in place of black.
  final Color? glow;

  /// The border of a style, in place of the [edge]. It is drawn above what is
  /// on the surface.
  final BorderSide? rim;

  /// The shadows, in place of the one from [lift].
  final List<BoxShadow>? shadows;

  /// A copy with the given values replaced.
  HyperFace copyWith({
    Color? fill,
    HyperMaterial? material,
    double? radius,
    double? smooth,
    double? opacity,
    Color? edge,
    double? edgeWidth,
    double? line,
    double? lineGap,
    HyperLift? lift,
    Color? glow,
    BorderSide? rim,
    List<BoxShadow>? shadows,
  }) => HyperFace(
    fill: fill ?? this.fill,
    material: material ?? this.material,
    radius: radius ?? this.radius,
    smooth: smooth ?? this.smooth,
    opacity: opacity ?? this.opacity,
    edge: edge ?? this.edge,
    edgeWidth: edgeWidth ?? this.edgeWidth,
    line: line ?? this.line,
    lineGap: lineGap ?? this.lineGap,
    lift: lift ?? this.lift,
    glow: glow ?? this.glow,
    rim: rim ?? this.rim,
    shadows: shadows ?? this.shadows,
  );

  @override
  bool operator ==(Object other) =>
      other is HyperFace &&
      other.fill == fill &&
      other.material == material &&
      other.radius == radius &&
      other.smooth == smooth &&
      other.opacity == opacity &&
      other.edge == edge &&
      other.edgeWidth == edgeWidth &&
      other.line == line &&
      other.lineGap == lineGap &&
      other.lift == lift &&
      other.glow == glow &&
      other.rim == rim &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    fill,
    material,
    radius,
    smooth,
    opacity,
    edge,
    edgeWidth,
    line,
    lineGap,
    lift,
    glow,
    rim,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(
        EnumProperty<HyperMaterial>(
          'material',
          material,
          defaultValue: HyperMaterial.solid,
        ),
      )
      ..add(DoubleProperty('radius', radius))
      ..add(DoubleProperty('smooth', smooth, defaultValue: 0))
      ..add(DoubleProperty('opacity', opacity, defaultValue: 1))
      ..add(ColorProperty('edge', edge, defaultValue: null))
      ..add(DiagnosticsProperty<BorderSide>('rim', rim, defaultValue: null))
      ..add(IterableProperty<BoxShadow>('shadows', shadows, defaultValue: null))
      ..add(EnumProperty<HyperLift>('lift', lift));
  }
}
