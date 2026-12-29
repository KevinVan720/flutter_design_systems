import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How deep the shadow of a piece that floats is.
///
/// {@category Surfaces}
enum HyperLift {
  /// It lies on the page.
  none,

  /// A bar, a round button.
  low,

  /// A menu, a note at the foot of the page.
  high,

  /// A dialog, a sheet. The page behind it goes dark, so it has no shadow.
  modal,
}

/// What a piece is made of.
///
/// {@category Surfaces}
enum HyperMaterial {
  /// Its colour alone.
  solid,

  /// A card: its colour alone on a plain page, and glass on a page with a
  /// ground of its own.
  card,

  /// Glass: what lies behind shows through, blurred. The opacity of the
  /// colour says how much of it is covered.
  glass,
}

/// How one piece looks at one moment: a box of one colour with round corners,
/// and the lines round it that say something.
///
/// {@category Surfaces}
@immutable
class HyperFace with Diagnosticable {
  /// A face filled with [fill].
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

  /// How far the corners of a button or a field reach along their sides.
  static const double soft = 0.16;

  /// How far a dialog's do.
  static const double softer = 0.28;

  /// Its colour. Its opacity is drawn too.
  final Color fill;

  /// What it is made of.
  final HyperMaterial material;

  /// How deep its corners are; half the shorter side at most.
  final double radius;

  /// How much further than a quarter circle the corners reach along the
  /// sides, as a share of [radius]; 0 for a circle.
  final double smooth;

  /// The whole piece's opacity; not that of what stands on it.
  final double opacity;

  /// The colour of the line on its edge; null for none.
  final Color? edge;

  /// How wide that line is, inside the edge.
  final double edgeWidth;

  /// The outline of keyboard focus, 0 to 1.
  final double line;

  /// How far that outline stands from the edge; inside it when negative.
  final double lineGap;

  /// Its shadow.
  final HyperLift lift;

  /// The colour of the shadow, in place of black: the round button's.
  final Color? glow;

  /// The line a style puts round the box, in place of [edge]. It lies over what
  /// stands on it.
  final BorderSide? rim;

  /// The shadows a style gives, in place of the look's own. Round a box that lets
  /// its ground through they show round it alone.
  final List<BoxShadow>? shadows;

  /// This with the values given changed.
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
