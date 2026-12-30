import 'package:flutter/widgets.dart';

import 'cap_label.dart';
import 'field.dart';

/// A day's number, with a short bar in [color] under it for [today].
Widget minimalTodayMark({
  required Widget figure,
  required Color color,
  required bool today,
}) {
  if (!today) return figure;
  final barColor = color;
  return SizedBox.expand(
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        figure,
        Builder(
          builder: (context) {
            // The figure stands centred by its capitals: larger text drops
            // its foot by half the capitals it adds.
            const size = MinimalFieldMetrics.valueType;
            final grown = MediaQuery.textScalerOf(context).scale(size) - size;
            return PositionedDirectional(
              bottom: 5 - grown * minimalCapHeight / 2,
              child: Container(
                width: 10,
                height: 2,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: const BorderRadius.all(Radius.circular(1)),
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}
