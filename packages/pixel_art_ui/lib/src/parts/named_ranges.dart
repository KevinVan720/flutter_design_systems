import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import 'choices.dart';
import 'select.dart';

/// A calendar with ranges to choose by their names, "Last 7 days": in a list
/// beside its months, or in a row over them where there is no room for it. Not
/// exported.
class PixelNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide.
  const PixelNamedRanges({
    super.key,
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.onChanged,
    required this.calendar,
  });

  /// What the calendar shows and has chosen.
  final RawCalendarController controller;

  /// The ranges.
  final List<RawNamedDateRange> ranges;

  /// How many months show.
  final int months;

  /// How wide they are at the least beside the list.
  final double width;

  /// Called with the range that is pressed.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  /// The room the list takes beside the months.
  static double roomOf(BuildContext context) => PixelGrid.of(context).art(100);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final grid = PixelGrid.of(context);
      final gap = grid.art(8);
      final room = roomOf(context);
      final beside = box.maxWidth >= width + room;
      final list = RawNamedDateRanges(
        controller: controller,
        months: months,
        ranges: ranges,
        onChanged: onChanged,
        direction: beside ? Axis.vertical : Axis.horizontal,
        spacing: beside ? 0 : grid.art(4),
        rangeBuilder: beside ? _row : _chip,
      );
      return beside
          ? Row(
              mainAxisSize: MainAxisSize.min,
              // The first name on the line of the month's.
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: gap,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: room - gap,
                    maxWidth: 1.5 * room,
                  ),
                  child: list,
                ),
                Flexible(child: calendar),
              ],
            )
          // The row runs on past the months where there is room for it.
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: grid.art(4),
              children: [list, calendar],
            );
    },
  );

  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) =>
      RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        selected: range.selected,
        semanticSelected: range.selected,
        builder: (context, states, _) => PixelMenuRow(
          label: Text(range.label),
          states: states,
          chosen: range.selected,
        ),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      PixelChip(
        label: Text(range.label),
        selected: range.selected,
        onSelected: range.onPressed == null ? null : (_) => range.onPressed!(),
        focusNode: range.focusNode,
      );
}
