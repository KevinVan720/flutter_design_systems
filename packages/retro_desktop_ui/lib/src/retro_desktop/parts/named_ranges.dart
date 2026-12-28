import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../controls.dart';
import '../glyphs.dart';
import '../theme.dart';
import '../tokens.dart';
import 'caps.dart';
import 'common.dart';

/// A calendar with ranges to choose by their names, "Last 7 days": in a list
/// beside its months, or in a row over them where there is no room for it. Not
/// exported.
class RetroDesktopNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide.
  const RetroDesktopNamedRanges({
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

  // As a menu's row: lit under the pointer and the keys, the chosen one held
  // in.
  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final enabled = range.onPressed != null;
    return RawButton(
      focusNode: range.focusNode,
      onPressed: range.onPressed,
      selected: range.selected,
      semanticSelected: range.selected,
      builder: (context, states, _) {
        final lit =
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final ink = lit ? c.onHighlight : (enabled ? c.text : c.textTertiary);
        return retroDesktopHeldWell(
          t,
          held: range.selected && !lit,
          sink: false,
          child: retroDesktopHighlightRow(
            context,
            highlighted: lit,
            enabled: enabled,
            shape: const RoundedRectangleBorder(),
            padding: const EdgeInsets.symmetric(
              horizontal: RetroDesktopSpacing.s12,
              vertical: RetroDesktopSpacing.s6 + RetroDesktopSpacing.px,
            ),
            child: Row(
              children: [
                Expanded(
                  child: RetroDesktopCaps(
                    Text(
                      range.label,
                      style: t.textTheme.chrome.copyWith(color: ink),
                    ),
                  ),
                ),
                if (range.selected)
                  const RetroDesktopGlyph(RawGlyph.check, size: 14),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      RetroDesktopChip(
        Text(range.label),
        filter: true,
        selected: range.selected,
        isEnabled: range.onPressed != null,
        onPressed: range.onPressed,
        focusNode: range.focusNode,
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(IterableProperty<String>('ranges', ranges.map((r) => r.label)))
      ..add(IntProperty('months', months))
      ..add(DoubleProperty('width', width))
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      );
  }
}
