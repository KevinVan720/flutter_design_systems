/// How a selected row of a list looks: a pale brand background, a short line at
/// its start and a check mark in the brand colour.
library;

import 'package:flutter/widgets.dart';

import '../colors.dart';
import '../components/pressable/pressable.dart';

/// The background of a row in [press]: pale brand colour when [chosen],
/// otherwise [resting] or its hovered and pressed grey.
Color fluent2RowFill(
  Fluent2Colors c,
  Fluent2Press press, {
  required bool chosen,
  required Color resting,
}) => chosen && press != Fluent2Press.disabled
    ? press.pick(
        c.brandBackground2,
        c.brandBackground2Hover,
        c.brandBackground2Pressed,
        c.brandBackground2,
      )
    : press.pick(
        resting,
        c.neutralBackground1Hover,
        c.neutralBackground1Pressed,
        resting,
      );

/// The text colour of a row in [press].
Color fluent2RowInk(
  Fluent2Colors c,
  Fluent2Press press, {
  required bool chosen,
}) => press.pick(
  chosen ? c.neutralForeground1Selected : c.neutralForeground1,
  c.neutralForeground1Hover,
  c.neutralForeground1Pressed,
  c.neutralForegroundDisabled,
);

/// The colour of a row's icon and second line in [press].
Color fluent2RowQuietInk(
  Fluent2Colors c,
  Fluent2Press press, {
  required bool chosen,
}) => press.pick(
  chosen ? c.neutralForeground2Selected : c.neutralForeground2,
  c.neutralForeground2Hover,
  c.neutralForeground2Pressed,
  c.neutralForegroundDisabled,
);

/// The colour of a selected row's check mark in [press].
Color fluent2ChosenColor(Fluent2Colors c, Fluent2Press press) =>
    press == Fluent2Press.disabled
    ? c.neutralForegroundDisabled
    : c.compoundBrandForeground1;

/// [row], with a short line at its start when [chosen], in [color] or else the
/// brand colour.
Widget fluent2ChosenRow({
  required Widget row,
  required bool chosen,
  required Fluent2Colors colors,
  required Fluent2Press press,
  Color? color,
}) {
  if (!chosen) return row;
  return Stack(
    children: [
      row,
      PositionedDirectional(
        start: 0,
        top: 0,
        bottom: 0,
        child: Center(
          child: Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color:
                  color ??
                  (press == Fluent2Press.disabled
                      ? colors.neutralForegroundDisabled
                      : colors.compoundBrandStroke),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
        ),
      ),
    ],
  );
}
