import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'cut.dart';
import 'label.dart';
import 'overlays.dart';
import 'theme.dart';

/// A calendar with ranges to choose by their names, "Last 7 days": in a list
/// beside its months, or in a row over them where there is no room for it. Not
/// exported.
class CyberdeckNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide.
  const CyberdeckNamedRanges({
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

  // As a row of a select's list, on the calendar's own surface.
  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final mark = cyberdeckMarkOf(theme, range.selected);
    return RawButton(
      focusNode: range.focusNode,
      onPressed: range.onPressed,
      selected: range.selected,
      semanticSelected: range.selected,
      builder: (context, states, _) {
        final style = RawStyleOf([theme.menuStyle], states);
        final (:fill, :ink, :active) = cyberdeckMenuRowColors(theme, style, {
          ...states,
          if (range.selected && mark == null) WidgetState.hovered,
        }, loss: false);
        return ConstrainedBox(
          constraints: cyberdeckConstraints(style, minHeight: 40),
          child: ColoredBox(
            color: active
                ? fill
                : mark == null
                ? c.surface.withValues(alpha: 0)
                : cyberdeckMarkedFill(theme, true, c.surface),
            child: CustomPaint(
              foregroundPainter: active ? null : mark,
              child: Padding(
                padding:
                    style.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: CyberdeckSpacing.medium,
                      vertical: CyberdeckSpacing.small,
                    ),
                child: Row(
                  children: [
                    Expanded(
                      child: cyberdeckText(
                        context,
                        Text(range.label),
                        style: cyberdeckTextOf(
                          theme.textTheme.body.copyWith(
                            color: ink,
                            fontWeight: range.selected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                          style.textStyle,
                        ),
                      ),
                    ),
                    if (range.selected)
                      cyberdeckGlyph(
                        context,
                        RawGlyph.check,
                        size: style.iconSize ?? 16,
                        color: ink,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      CyberdeckChip(
        label: Text(range.label),
        selected: range.selected,
        onSelected: range.onPressed == null ? null : (_) => range.onPressed!(),
        focusNode: range.focusNode,
      );
}
