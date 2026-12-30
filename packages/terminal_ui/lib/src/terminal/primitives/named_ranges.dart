import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/chips.dart';
import '../theme.dart';
import 'menu.dart';
import 'menu_marks.dart';

/// A calendar with ranges to choose by their name.
class TermNamedRanges extends StatelessWidget {
  /// The [ranges] beside or above [calendar].
  const TermNamedRanges({
    super.key,
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.onChanged,
    required this.calendar,
  });

  /// What the calendar shows and what is chosen.
  final RawCalendarController controller;

  /// The ranges.
  final List<RawNamedDateRange> ranges;

  /// How many months are shown.
  final int months;

  /// The least width of the months.
  final double width;

  /// Called with the range that is pressed.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  /// The width of the list beside the months.
  static double roomOf(BuildContext context) => context.termGrid.cols(20);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final grid = context.termGrid;
      final gap = grid.cols(2);
      final room = roomOf(context);
      final beside = box.maxWidth >= width + room;
      final list = TermMenuMarks.none(
        child: RawNamedDateRanges(
          controller: controller,
          months: months,
          ranges: ranges,
          onChanged: onChanged,
          direction: beside ? Axis.vertical : Axis.horizontal,
          spacing: beside ? 0 : grid.cellWidth,
          rangeBuilder: beside ? _row : _chip,
        ),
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
              spacing: grid.lines(0.5),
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
        builder: (context, states, _) =>
            TermMenuRow(label: Text(range.label), states: states),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      TermChip(
        label: Text(range.label),
        selected: range.selected,
        onSelected: range.onPressed == null ? null : (_) => range.onPressed!(),
        focusNode: range.focusNode,
      );
}
