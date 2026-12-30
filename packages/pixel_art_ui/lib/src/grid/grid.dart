import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The grid that Pixel draws on. One square of it is an art pixel: 2 logical
/// pixels wide by default, rounded to whole device pixels.
///
/// Use [unit], [art] and [ceilExtent] to size components of your own in whole
/// art pixels.
///
/// ```dart
/// final grid = PixelGrid.of(context);
/// SizedBox(width: grid.art(40), height: grid.art(20))
/// ```
///
/// {@category Grid}
@immutable
class PixelGrid with Diagnosticable {
  /// A grid whose art pixels are [artPixel] logical pixels wide.
  const PixelGrid({
    this.artPixel = PixelGrid.defaultArtPixel,
    required this.devicePixelRatio,
  }) : _scale = 1;

  // The grid inside a [PixelDeviceBox], whose layout units are device pixels.
  const PixelGrid._scaled(this.artPixel, this.devicePixelRatio, this._scale);

  /// The usual size of an art pixel: 2 logical pixels.
  static const double defaultArtPixel = 2;

  /// The size of an art pixel in logical pixels, before it is rounded to whole
  /// device pixels.
  final double artPixel;

  /// The device pixels in a logical pixel.
  final double devicePixelRatio;

  // Layout units per logical pixel: 1, or the device pixel ratio inside a
  // device box.
  final double _scale;

  /// The device pixels in an art pixel.
  int get devicePixels => math.max(1, (artPixel * devicePixelRatio).round());

  /// The size of an art pixel in logical pixels, or in device pixels inside a
  /// [PixelDeviceBox].
  double get unit => devicePixels / devicePixelRatio * _scale;

  /// The size of a device pixel, in the same unit as [unit].
  double get devicePixel => _scale / devicePixelRatio;

  /// The size of [n] art pixels.
  double art(num n) => n * unit;

  /// How many whole art pixels fit into [extent].
  int floor(double extent) => (extent / unit + 1e-6).floor();

  /// [extent] in art pixels, rounded to the nearest.
  int round(double extent) => (extent / unit).round();

  /// How many art pixels it takes to cover [extent].
  int ceil(double extent) => (extent / unit - 1e-6).ceil();

  /// [extent] rounded down to whole art pixels.
  double floorExtent(double extent) =>
      extent.isFinite ? floor(extent) * unit : extent;

  /// [extent] rounded up to whole art pixels.
  double ceilExtent(double extent) =>
      extent.isFinite ? ceil(extent) * unit : extent;

  /// The grid for content that is laid out in device pixels, as in a
  /// [PixelDeviceBox].
  PixelGrid get inDevicePixels =>
      PixelGrid._scaled(artPixel, devicePixelRatio, devicePixelRatio);

  /// How far to move a box at [global], its position in the window, to place it
  /// on the grid.
  Offset snap(Offset global) {
    final x = global.dx * devicePixelRatio, y = global.dy * devicePixelRatio;
    final ap = devicePixels;
    final sx = (x / ap).round() * ap, sy = (y / ap).round() * ap;
    return Offset((sx - x) * devicePixel, (sy - y) * devicePixel);
  }

  /// The grid for [context]: that of the nearest [PixelGridScope], or one of
  /// [defaultArtPixel].
  static PixelGrid of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PixelGridScope>()?.grid ??
      PixelGrid(devicePixelRatio: MediaQuery.devicePixelRatioOf(context));

  @override
  bool operator ==(Object other) =>
      other is PixelGrid &&
      other.artPixel == artPixel &&
      other.devicePixelRatio == devicePixelRatio &&
      other._scale == _scale;

  @override
  int get hashCode => Object.hash(artPixel, devicePixelRatio, _scale);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('artPixel', artPixel))
      ..add(DoubleProperty('devicePixelRatio', devicePixelRatio))
      ..add(IntProperty('devicePixels', devicePixels));
  }
}

/// Gives the widgets below it a [PixelGrid]. The theme has one for the whole
/// app.
///
/// {@category Grid}
class PixelGridScope extends InheritedWidget {
  /// Gives [child] the [grid].
  const PixelGridScope({super.key, required this.grid, required super.child});

  /// The grid.
  final PixelGrid grid;

  @override
  bool updateShouldNotify(PixelGridScope oldWidget) => oldWidget.grid != grid;
}
