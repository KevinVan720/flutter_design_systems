import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'cut.dart';
import 'label.dart';
import 'theme.dart';
import 'touched.dart';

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

  // A cut block, as the days beside it are.
  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final border = cyberdeckBorder(theme, RawCorner.extraSmall);
    final mark = cyberdeckMarkOf(theme, range.selected);
    final filled = range.selected && mark == null;
    final rest = cyberdeckMarkedFill(theme, mark != null, c.surface);
    return RawButton(
      focusNode: range.focusNode,
      onPressed: range.onPressed,
      selected: range.selected,
      semanticSelected: range.selected,
      builder: (context, states, _) {
        final fill = filled ? c.fill : cyberdeckTouchedFill(c, states, rest);
        final touched = !filled && cyberdeckTouched(states);
        return CyberdeckPips(
          shown: states.contains(WidgetState.focused),
          color: c.focus,
          border: border,
          spec: const CyberdeckPipSpec.cut(4),
          child: CyberdeckSurface(
            fill: fill,
            edge: filled
                ? c.fillEdge
                : touched
                ? c.line
                : rest,
            width: theme.stroke * (filled ? 1.5 : 1),
            foreground: range.onPressed == null
                ? c.textFaint
                : filled
                ? c.onFill
                : c.text,
            border: border,
            builder: (context, ink) => CustomPaint(
              foregroundPainter: mark,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.medium,
                    vertical: CyberdeckSpacing.small,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: cyberdeckText(
                          context,
                          Text(range.label),
                          style: theme.textTheme.body.copyWith(
                            color: ink,
                            fontWeight: range.selected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (range.selected)
                        cyberdeckGlyph(
                          context,
                          RawGlyph.check,
                          size: 16,
                          color: ink,
                        ),
                    ],
                  ),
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
