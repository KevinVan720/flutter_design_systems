import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'scale.dart';

/// The corners of Spectrum's parts.
///
/// ```dart
/// // Buttons as square as the tools.
/// SpectrumThemeData.light(corners: const SpectrumCorners(button: 8))
/// ```
///
/// {@category Theme}
@immutable
class SpectrumCorners with Diagnosticable {
  /// The look's own corners, those given changed.
  const SpectrumCorners({
    this.button = double.infinity,
    this.control = 8,
    this.box = 4,
    this.card = 10,
    this.menu = 10,
    this.panel = 16,
  });

  /// [radius] for every part.
  const SpectrumCorners.all(double radius)
    : button = radius,
      control = radius,
      box = radius,
      card = radius,
      menu = radius,
      panel = radius;

  /// A button that decides, a search field: round ends.
  final double button;

  /// A tool, a field, a picker, a row, at the medium size.
  final double control;

  /// A check box, a tab's ring of focus, a small picture.
  final double box;

  /// A card.
  final double card;

  /// A menu or a popover.
  final double menu;

  /// A dialog, a sheet, the content on a frame; a prompt field, whose large form
  /// is half as round again.
  final double panel;

  /// [radius] as a control of [size] takes it: an eighth more with each size,
  /// in whole pixels.
  static double at(double radius, SpectrumSize size) => radius.isFinite
      ? (radius * math.pow(1.125, size.step) + 0.001).roundToDouble()
      : radius;

  List<double> get _all => [button, control, box, card, menu, panel];

  /// Between [a] and [b].
  static SpectrumCorners lerp(SpectrumCorners a, SpectrumCorners b, double t) {
    if (a == b) return a;
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    return SpectrumCorners(
      button: l(a.button, b.button),
      control: l(a.control, b.control),
      box: l(a.box, b.box),
      card: l(a.card, b.card),
      menu: l(a.menu, b.menu),
      panel: l(a.panel, b.panel),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SpectrumCorners && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('button', button))
      ..add(DoubleProperty('control', control))
      ..add(DoubleProperty('box', box))
      ..add(DoubleProperty('card', card))
      ..add(DoubleProperty('menu', menu))
      ..add(DoubleProperty('panel', panel));
  }
}

/// How far a piece stands over the page.
///
/// {@category Surfaces}
enum SpectrumElevation {
  /// On the page: no shadow.
  none([]),

  /// A card.
  emphasized([(2, 8, 0.08), (1, 4, 0.04), (0, 1, 0.08)]),

  /// A menu, a panel, a card under a pointer.
  elevated([(4, 12, 0.08), (2, 6, 0.04), (0, 2, 0.12)]),

  /// What is being dragged.
  dragged([(12, 16, 0.08), (6, 8, 0.04), (0, 6, 0.16)]);

  const SpectrumElevation(this._layers);

  final List<(double, double, double)> _layers;

  /// Its layers of shadow, three times as strong in the dark look.
  List<BoxShadow> shadows({required bool isDark}) => [
    for (final (y, blur, share) in _layers)
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, isDark ? share * 3 : share),
        offset: Offset(0, y),
        // Spectrum's blur is twice the spread of the shadow's edge; Flutter
        // counts it by another rule.
        blurRadius: math.max(0.01, (blur / 2 - 0.5) / 0.57735),
      ),
  ];
}
