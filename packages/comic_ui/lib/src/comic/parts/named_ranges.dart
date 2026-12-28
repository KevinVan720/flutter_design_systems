import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../controls.dart';
import '../knobs.dart';
import '../pickers.dart' show ComicMonthsAbreast;
import '../raised.dart';

/// A calendar with ranges to choose by their names, "Last 7 days": in a list
/// beside its months, or in a row over them where there is no room for it. Not
/// exported.
class ComicNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide.
  const ComicNamedRanges({
    super.key,
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.widest,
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

  /// How wide they are at the most there.
  final double widest;

  /// Called with the range that is pressed.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  /// The room the list takes beside the months.
  static const double room = 216;

  static const double _gap = 16;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final beside = box.maxWidth >= width + room;
      final list = RawNamedDateRanges(
        controller: controller,
        months: months,
        ranges: ranges,
        onChanged: onChanged,
        direction: beside ? Axis.vertical : Axis.horizontal,
        spacing: beside ? 0 : 8,
        rangeBuilder: beside ? _row : _chip,
      );
      return beside
          ? Row(
              mainAxisSize: MainAxisSize.min,
              // The first name on the line of the month's.
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: _gap,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: room - _gap,
                    maxWidth: 1.5 * room,
                  ),
                  child: list,
                ),
                Flexible(
                  child: ComicMonthsAbreast(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: widest),
                      child: calendar,
                    ),
                  ),
                ),
              ],
            )
          // The row runs on past the months where there is room for it.
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              // Clear of the arrows' plates.
              spacing: ComicSpace.gap,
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
        builder: (context, states, _) => ComicMenuRowBox(
          // The chosen one is marked, not lit.
          states: states.difference(const {WidgetState.selected}),
          label: Text(range.label),
          checked: range.selected,
          ground: const Color(0x00000000),
        ),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      ComicChip(
        Text(range.label),
        selected: range.selected,
        onPressed: range.onPressed,
        focusNode: range.focusNode,
      );
}
