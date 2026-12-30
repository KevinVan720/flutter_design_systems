import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'scale.dart';

/// The radius of the corners of each kind of component.
///
/// ```dart
/// // Buttons as square as the tools.
/// SpectrumThemeData.light(corners: const SpectrumCorners(button: 8))
/// ```
///
/// {@category Theme}
@immutable
class SpectrumCorners with Diagnosticable {
  /// The default corners, with the ones you give.
  const SpectrumCorners({
    this.button = double.infinity,
    this.control = 8,
    this.box = 4,
    this.card = 10,
    this.menu = 10,
    this.panel = 16,
  });

  /// The same [radius] for all components.
  const SpectrumCorners.all(double radius)
    : button = radius,
      control = radius,
      box = radius,
      card = radius,
      menu = radius,
      panel = radius;

  /// Buttons and search fields, which have round ends by default. Action
  /// buttons use [control].
  final double button;

  /// Action buttons, fields, pickers and rows, in the medium size.
  final double control;

  /// Checkboxes and small pictures.
  final double box;

  /// Cards.
  final double card;

  /// Menus and popovers.
  final double menu;

  /// Dialogs, sheets and the columns of a board. A large prompt field has one
  /// and a half times this.
  final double panel;

  /// The radius for a control of [size], from the [radius] of a medium one.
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

/// The height of a surface above the page, which its shadow shows.
///
/// {@category Surfaces}
enum SpectrumElevation {
  /// On the page, without a shadow.
  none([]),

  /// A card.
  emphasized([(2, 8, 0.08), (1, 4, 0.04), (0, 1, 0.08)]),

  /// A menu, a dialog, or a card on hover.
  elevated([(4, 12, 0.08), (2, 6, 0.04), (0, 2, 0.12)]),

  /// Something that is dragged.
  dragged([(12, 16, 0.08), (6, 8, 0.04), (0, 6, 0.16)]);

  const SpectrumElevation(this._layers);

  final List<(double, double, double)> _layers;

  /// The shadows. They are three times as strong in dark mode.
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
