import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The corners of Nothing's parts.
///
/// ```dart
/// // Everything square but the switches and the knobs.
/// NothingThemeData.light(corners: const NothingCorners.all(0))
/// ```
///
/// {@category Theme}
@immutable
class NothingCorners with Diagnosticable {
  /// The look's own corners, those given changed.
  const NothingCorners({
    this.control = double.infinity,
    this.field = 11,
    this.group = 16,
    this.inner = 4,
    this.card = 24,
    this.dialog = 20,
    this.menu = 16,
    this.sheet = 24,
  });

  /// [radius] for every part.
  const NothingCorners.all(double radius)
    : control = radius,
      field = radius,
      group = radius,
      inner = radius,
      card = radius,
      dialog = radius,
      menu = radius,
      sheet = radius;

  /// A button, a chip, segments, a search field: round ends.
  final double control;

  /// A text field.
  final double field;

  /// The outer corners of a group of rows.
  final double group;

  /// The corners between two rows of a group.
  final double inner;

  /// A card that stands by itself.
  final double card;

  /// A dialog.
  final double dialog;

  /// A menu.
  final double menu;

  /// The upper corners of a sheet.
  final double sheet;

  List<double> get _all => [
    control,
    field,
    group,
    inner,
    card,
    dialog,
    menu,
    sheet,
  ];

  /// Between [a] and [b].
  static NothingCorners lerp(NothingCorners a, NothingCorners b, double t) {
    if (a == b) return a;
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    return NothingCorners(
      control: l(a.control, b.control),
      field: l(a.field, b.field),
      group: l(a.group, b.group),
      inner: l(a.inner, b.inner),
      card: l(a.card, b.card),
      dialog: l(a.dialog, b.dialog),
      menu: l(a.menu, b.menu),
      sheet: l(a.sheet, b.sheet),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NothingCorners && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('control', control))
      ..add(DoubleProperty('field', field))
      ..add(DoubleProperty('group', group))
      ..add(DoubleProperty('inner', inner))
      ..add(DoubleProperty('card', card))
      ..add(DoubleProperty('dialog', dialog))
      ..add(DoubleProperty('menu', menu))
      ..add(DoubleProperty('sheet', sheet));
  }
}

/// How large the parts and their words are drawn.
///
/// {@category Theme}
enum NothingDensity {
  /// A phone's and a tablet's sizes: rows 52 high with words of 18.
  comfortable,

  /// A desktop's: rows 44 high with words of 15.
  compact;

  /// The one a window gets when a theme names none: compact on a desktop that
  /// is at least 900 wide.
  static NothingDensity of(BuildContext context) =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.windows ||
        TargetPlatform.linux =>
          (MediaQuery.maybeSizeOf(context)?.width ?? 0) >= 900
              ? compact
              : comfortable,
        _ => comfortable,
      };
}
