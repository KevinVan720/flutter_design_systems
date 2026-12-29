import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/theme.dart';
import 'chip.dart';
import 'common.dart';
import 'edge_fade.dart';

/// A calendar with ranges to choose by their names, "Last 7 days": in a list
/// beside its months, or in a row over them where there is no room for it. Not
/// exported.
class WeNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide.
  const WeNamedRanges({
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

  /// How wide they are at their widest.
  final double width;

  /// Called with the range that is pressed.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  static const double _list = 224;

  /// The room the list takes beside the months.
  static const double room = _list + 2 * weSide;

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
      if (!beside) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            WeEdgeFade(child: list),
            calendar,
          ],
        );
      }
      return Stack(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: _list, child: list),
              const SizedBox(width: 2 * weSide),
              Flexible(child: calendar),
            ],
          ),
          const PositionedDirectional(
            start: _list + weSide,
            top: 0,
            bottom: 0,
            child: WeHairline(direction: Axis.vertical),
          ),
        ],
      );
    },
  );

  Widget _row(
    BuildContext context,
    RawNamedDateRangeDetails range,
  ) => RawButton(
    focusNode: range.focusNode,
    onPressed: range.onPressed,
    selected: range.selected,
    semanticSelected: range.selected,
    builder: (context, states, _) {
      final part = WePart(context, [WeTheme.of(context).listTileStyle], states);
      return WePressable(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The words stand on the line of what is over and under the
            // calendar; the grey of a row reaches the edge beside them.
            PositionedDirectional(
              start: -weSide,
              end: -weSide,
              top: 0,
              bottom: 0,
              child: WeSurface(
                face: part.face(
                  WeFace(veil: part.veil, radius: 0, focusGap: -2),
                  rim: false,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            if (range.label != ranges.first.label)
              const PositionedDirectional(
                start: 0,
                end: -weSide,
                top: 0,
                child: WeHairline(),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        range.label,
                        style: part.text(
                          part.type.body,
                          part.ink(part.colors.ink),
                        ),
                      ),
                    ),
                    if (range.selected)
                      WeIcon(WeIcons.done, size: 20, color: part.colors.accent),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  static Widget _chip(BuildContext context, RawNamedDateRangeDetails range) =>
      WeChip(
        label: Text(range.label),
        selected: range.selected,
        enabled: range.onPressed != null,
        onSelected: (_) => range.onPressed?.call(),
        focusNode: range.focusNode,
      );
}
