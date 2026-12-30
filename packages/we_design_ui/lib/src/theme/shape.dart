import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';

/// The radius of the corners of each kind of component.
///
/// ```dart
/// // Everything square but the switches and the knobs.
/// WeThemeData.light(corners: const WeCorners.all(0))
/// ```
///
/// {@category Theme}
@immutable
class WeCorners with Diagnosticable {
  /// The default corners, with the ones you give.
  const WeCorners({
    this.control = 8,
    this.small = 6,
    this.tag = 4,
    this.card = 8,
    this.dialog = 12,
    this.sheet = 12,
    this.menu = 8,
    this.toast = 8,
  });

  /// The same [radius] for all components.
  const WeCorners.all(double radius)
    : control = radius,
      small = radius,
      tag = radius,
      card = radius,
      dialog = radius,
      sheet = radius,
      menu = radius,
      toast = radius;

  /// Buttons, and the background of a selected row.
  final double control;

  /// Small buttons and search fields.
  final double small;

  /// Tags, pictures beside a name and the smallest buttons.
  final double tag;

  /// Groups of rows that don't touch the edges of the window.
  final double card;

  /// Dialogs.
  final double dialog;

  /// The upper corners of a sheet, or all of them when it is in the middle of
  /// the window.
  final double sheet;

  /// Menus.
  final double menu;

  /// Toasts and tooltips.
  final double toast;

  List<double> get _all => [
    control,
    small,
    tag,
    card,
    dialog,
    sheet,
    menu,
    toast,
  ];

  /// Between [a] and [b].
  static WeCorners lerp(WeCorners a, WeCorners b, double t) {
    if (a == b) return a;
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    return WeCorners(
      control: l(a.control, b.control),
      small: l(a.small, b.small),
      tag: l(a.tag, b.tag),
      card: l(a.card, b.card),
      dialog: l(a.dialog, b.dialog),
      sheet: l(a.sheet, b.sheet),
      menu: l(a.menu, b.menu),
      toast: l(a.toast, b.toast),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WeCorners && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('control', control))
      ..add(DoubleProperty('small', small))
      ..add(DoubleProperty('tag', tag))
      ..add(DoubleProperty('card', card))
      ..add(DoubleProperty('dialog', dialog))
      ..add(DoubleProperty('sheet', sheet))
      ..add(DoubleProperty('menu', menu))
      ..add(DoubleProperty('toast', toast));
  }
}
