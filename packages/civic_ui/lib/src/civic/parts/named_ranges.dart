import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../components/chip/chip.dart';
import 'list_option.dart';

/// A calendar with a list of named ranges, such as "Last 7 days".
class CivicNamedRanges extends StatelessWidget {
  /// The list [ranges] beside or above [calendar].
  const CivicNamedRanges({
    super.key,
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.onChanged,
    required this.calendar,
  });

  /// The calendar's selected range.
  final RawCalendarController controller;

  /// The named ranges.
  final List<RawNamedDateRange> ranges;

  /// How many months are shown.
  final int months;

  /// The width of the months.
  final double width;

  /// Called with the pressed range.
  final ValueChanged<RawDateRange> onChanged;

  /// The calendar.
  final Widget calendar;

  /// The width of the list beside the calendar.
  static const double room = 208;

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
                Flexible(child: calendar),
              ],
            )
          // The row runs on past the months where there is room for it.
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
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
        builder: (context, states, _) => CivicListOption(
          label: range.label,
          chosen: range.selected,
          hovered: states.contains(WidgetState.hovered),
          pressed: states.contains(WidgetState.pressed),
          focused: states.contains(WidgetState.focused),
          enabled: range.onPressed != null,
        ),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      CivicChip(
        label: Text(range.label),
        selected: range.selected,
        onSelected: range.onPressed == null ? null : (_) => range.onPressed!(),
        focusNode: range.focusNode,
      );
}
