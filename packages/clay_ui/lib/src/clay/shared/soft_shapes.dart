/// Clay's outlines as borders, for the shadows ui_core draws without a blur
/// ([paintSoftShadow] and its neighbours): a browser's engine blurs every one of
/// them in passes of its own, again in every frame. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show paintSoftShadow;

import 'plain_corners.dart';
import 'sprites.dart';

/// An outline and nothing else: a border whose shadow is wanted, not its line.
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

/// The outline of a part with corners of [radius] ([clayAddShape]), or [given]'s,
/// [inset] inside its box.
@immutable
class ClayPartShape extends ClaySoftShape {
  /// A part's outline.
  ClayPartShape(this.radius, {this.given, this.inset = 0})
    : _plain = clayPlainCorners;

  /// Its corners' radius.
  final double radius;

  /// An outline of the app's own in its place.
  final ShapeBorder? given;

  /// How far inside the box it lies; outside, below 0.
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

/// What of [part] is not under it once it has moved [by], and the other way round:
/// the band along its edge that a glaze lights.
@immutable
class ClayBandShape extends ClaySoftShape {
  /// The band [by] wide of [part].
  const ClayBandShape(this.part, this.by);

  /// The part.
  final ClayPartShape part;

  /// How far it is moved.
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
