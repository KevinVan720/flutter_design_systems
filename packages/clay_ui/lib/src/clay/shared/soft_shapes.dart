/// Claymorphism's shapes as borders, for [paintSoftShadow], which draws a shadow without a blur. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show paintSoftShadow;

import 'plain_corners.dart';
import 'sprites.dart';

/// A border that is only an outline, for its shadow.
abstract class ClaySoftShape extends ShapeBorder {
  /// An outline.
  const ClaySoftShape();

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

/// The outline of a component with corners of [radius], or [given], moved in by [inset].
@immutable
class ClayPartShape extends ClaySoftShape {
  /// The outline of a component.
  ClayPartShape(this.radius, {this.given, this.inset = 0})
    : _plain = clayPlainCorners;

  /// The corner radius.
  final double radius;

  /// An outline in place of the corners.
  final ShapeBorder? given;

  /// How far it is inside the box, or with a value below 0 outside it.
  final double inset;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final box = rect.deflate(inset);
    if (given case final given?) {
      return given.getOuterPath(box, textDirection: textDirection);
    }
    final path = Path();
    clayAddShape(path, box, radius);
    return path;
  }

  @override
  bool operator ==(Object other) =>
      other is ClayPartShape &&
      other.radius == radius &&
      other.given == given &&
      other.inset == inset &&
      other._plain == _plain;

  // Whether its corners were plain as it was made: its path is another one then.
  final bool _plain;

  @override
  int get hashCode => Object.hash(radius, given, inset, _plain);
}

/// The narrow band along the edge of [part] that a shiny surface has.
@immutable
class ClayBandShape extends ClaySoftShape {
  /// The band of [part], as wide as [by].
  const ClayBandShape(this.part, this.by);

  /// The shape that has the band.
  final ClayPartShape part;

  /// The width of the band on each axis.
  final Offset by;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()
    ..fillType = PathFillType.evenOdd
    ..addPath(
      part.getOuterPath(rect, textDirection: textDirection),
      Offset.zero,
    )
    ..addPath(
      part.getOuterPath(rect.shift(by), textDirection: textDirection),
      Offset.zero,
    );

  @override
  bool operator ==(Object other) =>
      other is ClayBandShape && other.part == part && other.by == by;

  @override
  int get hashCode => Object.hash(part, by);
}
