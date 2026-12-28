import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import 'common.dart';
import 'tag.dart';

/// A calendar with ranges to choose by their names, "Last 7 days": in a list
/// beside its months, or in a row over them where there is no room for it. Not
/// exported.
class AntNamedRanges extends StatelessWidget {
  /// The [ranges] of [calendar], whose [months] months are [width] wide; as
  /// wide as they can be when null.
  const AntNamedRanges({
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

  /// How wide they are.
  final double? width;

  /// Called with the range that is pressed.
  final ValueChanged<RawDateRange> onChanged;

  /// The months.
  final Widget calendar;

  /// The room the list takes beside the months.
  static const double room = 144;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final part = AntPart(context, const [], const {});
      // A field's panel can scroll to the side: there the window counts.
      final most = box.hasBoundedWidth
          ? box.maxWidth
          : MediaQuery.sizeOf(context).width - 16;
      final beside = most >= (width ?? 440 * months) + room;
      final list = RawNamedDateRanges(
        controller: controller,
        months: months,
        ranges: ranges,
        onChanged: onChanged,
        direction: beside ? Axis.vertical : Axis.horizontal,
        spacing: part.metrics.xs,
        rangeBuilder: beside ? _row : _tag,
      );
      if (!beside) {
        final side = part.isMobile ? 12.0 : part.metrics.xs;
        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(side, side, side, 0),
                child: list,
              ),
              calendar,
            ],
          ),
        );
      }
      final days = DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: part.colors.split),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 1),
          child: calendar,
        ),
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        // The first name on the line of the month's.
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: room - 1,
              maxWidth: 1.5 * room,
            ),
            child: Padding(
              padding: EdgeInsets.all(part.metrics.xs),
              child: list,
            ),
          ),
          if (box.hasBoundedWidth) Flexible(child: days) else days,
        ],
      );
    },
  );

  static Widget _row(BuildContext context, RawNamedDateRangeDetails range) =>
      RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        selected: range.selected,
        semanticSelected: range.selected,
        mouseCursor: AntPart.cursor(const [], enabled: range.onPressed != null),
        builder: (context, states, _) {
          final part = AntPart(context, const [], states);
          final c = part.colors;
          final over = part.isHovered || part.isPressed;
          final words = part.type.base;
          final line = words.fontSize! * words.height!;
          final small = part.metrics.controlHeightSmall;
          return AntPressable(
            minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
            child: part.surface(
              AntFace(
                fill: part.isDisabled
                    ? c.fillTertiary.withValues(alpha: 0)
                    : range.selected
                    ? (over ? c.primary.bgHover : c.primary.bg)
                    : c.fillTertiary.withValues(alpha: over ? null : 0),
                radius: part.corners.sm,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: part.metrics.xs,
                  vertical: (small - line).clamp(0, small) / 2,
                ),
                child: Text(
                  range.label,
                  // As a select's chosen option: strong, in the text's colour.
                  style: part.text(
                    range.selected
                        ? words.copyWith(fontWeight: FontWeight.w600)
                        : words,
                    part.isDisabled ? c.textQuaternary : c.text,
                  ),
                ),
              ),
            ),
          );
        },
      );

  static Widget _tag(BuildContext context, RawNamedDateRangeDetails range) =>
      AntCheckableTag(
        checked: range.selected,
        onChanged: range.onPressed == null ? null : (_) => range.onPressed!(),
        focusNode: range.focusNode,
        child: Text(range.label),
      );
}
