import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'chip.dart';
import 'select.dart' show AuroraMenuRow;

/// A calendar with ranges that can be chosen by a name.
class AuroraNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide.
  const AuroraNamedRanges({
    super.key,
    required this.controller,
    required this.ranges,
    required this.months,
    required this.width,
    required this.onChanged,
    required this.calendar,
  });

  /// What is shown and chosen.
  final RawCalendarController controller;

  /// The ranges.
  final List<RawNamedDateRange> ranges;

  /// How many months are shown.
  final int months;

  /// Their greatest width.
  final double width;

  /// Called with the range that is pressed.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  /// The width of the list beside the months.
  static const double room = 200;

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
        builder: (context, states, _) => AuroraMenuRow(
          label: Text(range.label),
          states: states,
          chosen: range.selected,
        ),
      );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      AuroraChip(
        label: Text(range.label),
        selected: range.selected,
        enabled: range.onPressed != null,
        onSelected: (_) => range.onPressed?.call(),
        focusNode: range.focusNode,
      );
}
