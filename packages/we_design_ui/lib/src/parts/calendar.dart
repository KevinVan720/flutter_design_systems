import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'ground.dart';
import 'named_ranges.dart';
import 'page.dart';
import 'well.dart';

/// The days from [start] to [end], both of them in it.
///
/// {@category Inputs}
@immutable
class WeDateRange {
  /// The days from [start] to [end].
  const WeDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is WeDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'WeDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A month of days to choose one from, or a span of them; the chosen day is on
/// green, and today has a dot under it.
///
/// Arrow keys go through the days, Page Up and Page Down through the months.
///
/// ```dart
/// WeCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class WeCalendar extends StatefulWidget {
  /// A month to choose one day from.
  const WeCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       namedRanges = const [],
       months = 1,
       _range = false;

  /// A month to choose a span of days from: one press on its first day, one on
  /// its last.
  const WeCalendar.range({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onRangeChanged,
    this.selectedRange,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.namedRanges = const [],
    this.autofocus = false,
    this.style,
  }) : selectedDate = null,
       onDateChanged = null,
       _range = true;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The day chosen.
  final DateTime? selectedDate;

  /// Called with the day chosen; null turns the calendar off.
  final ValueChanged<DateTime>? onDateChanged;

  /// The span chosen.
  final WeDateRange? selectedRange;

  /// Called with the span once both its ends are chosen; null turns the
  /// calendar off.
  final ValueChanged<WeDateRange>? onRangeChanged;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months stand side by side.
  final int months;

  /// Ranges to choose by their names, such as "Last 7 days", beside the months
  /// or in a row over them, the one with the days chosen marked. None by
  /// default.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it opens.
  final bool autofocus;

  /// Its look over [WeThemeData.calendarStyle]: the ground of the
  /// chosen day and the figures.
  final WeStyle? style;

  final bool _range;

  @override
  State<WeCalendar> createState() => _WeCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<DateTime>(
          'selectedDate',
          selectedDate,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WeDateRange>(
          'selectedRange',
          selectedRange,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeCalendarState extends State<WeCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    mode: widget._range ? RawCalendarMode.range : RawCalendarMode.single,
    selectedDate: widget.selectedDate,
    selectedRange: switch (widget.selectedRange) {
      final span? => RawDateRange(span.start, span.end),
      null => null,
    },
    currentDate: widget.currentDate,
    selectable: (day) =>
        _enabled && (widget.selectableDayPredicate?.call(day) ?? true),
  );

  @override
  void didUpdateWidget(WeCalendar old) {
    super.didUpdateWidget(old);
    final rebuilt =
        old.firstDate != widget.firstDate ||
        old.lastDate != widget.lastDate ||
        old._range != widget._range;
    final moved = widget._range
        ? widget.selectedRange != old.selectedRange &&
              widget.selectedRange?.start != _controller.selectedRange?.start
        : widget.selectedDate != null &&
              _dayOf(widget.selectedDate!) != _controller.selectedDate;
    if (rebuilt || moved) {
      _controller.dispose();
      _controller = _make();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(DateTime day) {
    if (!widget._range) {
      widget.onDateChanged?.call(day);
      return;
    }
    if (_controller.selectedRange case RawDateRange(
      :final start,
      :final end?,
    )) {
      widget.onRangeChanged?.call(WeDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendar = WeMonths(
      controller: _controller,
      months: widget.months,
      autofocus: widget.autofocus,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : WeNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: WeMonths.widthOf(context, months: widget.months),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// Round months that take all the width they are given: those in a sheet. Not
/// exported.
class WeSpread extends InheritedWidget {
  /// Spreads the months in [child].
  const WeSpread({super.key, required super.child});

  /// Whether the months at [context] are spread.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WeSpread>() != null;

  @override
  bool updateShouldNotify(WeSpread oldWidget) => false;
}

/// The months of [controller], drawn. Not exported.
class WeMonths extends StatelessWidget {
  /// The months of [controller].
  const WeMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.autofocus = false,
    this.onChanged,
    this.style,
  });

  /// What is shown and chosen.
  final RawCalendarController controller;

  /// How many stand side by side.
  final int months;

  /// Whether a day takes the focus when it opens.
  final bool autofocus;

  /// Called with the day that is pressed.
  final ValueChanged<DateTime>? onChanged;

  /// Its look over [WeThemeData.calendarStyle].
  final WeStyle? style;

  static const double _gap = 32;

  /// How wide [months] of them are at their widest.
  static double widthOf(BuildContext context, {int months = 1}) =>
      months * dayOf(context) * 7 + (months - 1) * _gap;

  /// How wide a day is where it has its own width, and how high.
  static double dayOf(BuildContext context) =>
      44 +
      // Seven days have to fit a phone, so past 130 % the figures stay as they
      // are.
      math.max(
        0,
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(17) -
            20,
      );

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Builder(builder: _build),
  );

  int _placeOf(DateTime month) {
    final first = controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
  }

  Widget _build(BuildContext context) {
    final layers = [style, WeTheme.of(context).calendarStyle];
    final part = WePart(context, layers, const {});
    final c = part.colors;
    final text = part.type;
    final words = RawWidgetsLocalizations.of(context);
    final day = dayOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: WeSpread.of(context) || weIsPhone(context)
            ? double.infinity
            : months * day * 7 + (months - 1) * _gap,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final reach = math.min(day, 44.0);
          final seventh = (box.maxWidth - (months - 1) * _gap) / (7 * months);
          // What a finger's room is wider than the day's own column.
          final over = math.max(0.0, (reach - seventh) / 2);
          return RawCalendarDatePicker(
            controller: controller,
            months: months,
            autofocus: autofocus,
            onChanged: onChanged,
            showOutsideDays: false,
            // Where seven days do not fit, a finger still finds each.
            minDayWidth: reach,
            headerBuilder: (context, header) {
              final place = _placeOf(header.month);
              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                // Months side by side share one pair of arrows, each over the
                // middle of a column of days: back over the first month, on over
                // the last.
                child: Row(
                  children: [
                    Expanded(
                      child: place > 0
                          ? const SizedBox()
                          : Center(
                              child: WeFieldButton(
                                icon: const WeIcon(WeIcons.chevronStart),
                                semanticLabel: words.previousMonthTooltip,
                                onPressed: header.previous,
                              ),
                            ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        header.label,
                        textAlign: TextAlign.center,
                        style: part.text(text.title, part.ink(c.ink)),
                      ),
                    ),
                    Expanded(
                      child: place < months - 1
                          ? const SizedBox()
                          : Center(
                              child: WeFieldButton(
                                icon: const WeIcon(WeIcons.arrow),
                                semanticLabel: words.nextMonthTooltip,
                                onPressed: header.next,
                              ),
                            ),
                    ),
                  ],
                ),
              );
            },
            weekdayBuilder: (context, weekday, label) => SizedBox(
              height: 24,
              child: Center(
                child: Text(
                  words.formatNarrowWeekday(weekday),
                  style: text.caption.copyWith(color: c.inkMuted),
                ),
              ),
            ),
            monthsBuilder: (context, list) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [for (final month in list) Expanded(child: month)],
            ),
            dayBuilder: (context, details, states) => _day(
              Color.alphaBlend(c.fill, WeGround.colorOf(context)),
              words.firstDayOfWeek,
              WePart(context, layers, {
                ...states,
                if (!details.enabled) WidgetState.disabled,
              }),
              details,
              day,
              over,
            ),
          );
        },
      ),
    );
  }

  Widget _day(
    Color ground,
    int firstWeekday,
    WePart part,
    RawCalendarDayDetails day,
    double size,
    double over,
  ) {
    final c = part.colors;
    final chosen =
        day.selected || day.isRangeStart || day.isRangeEnd || day.isPreviewEnd;
    final whole = switch (controller.selectedRange) {
      RawDateRange(:final start, :final end?) => start != end,
      _ => false,
    };
    final spans = (day.inRange || day.inPreview) && (whole || day.inPreview);
    // The span is a block of its own in each week.
    final date = day.date;
    final begins =
        day.isRangeStart || date.day == 1 || date.weekday == firstWeekday;
    final ends =
        day.isRangeEnd ||
        day.isPreviewEnd ||
        date.day == DateTime(date.year, date.month + 1, 0).day ||
        date.weekday % 7 + 1 == firstWeekday;
    final ink = part.isDisabled
        ? c.inkOff
        : chosen
        ? c.onAccent
        : c.ink;
    final figure = part.text(
      part.type.body.copyWith(
        fontWeight: chosen ? FontWeight.w500 : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      ink,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: over, vertical: 2),
      child: SizedBox(
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (spans)
              Positioned.fill(
                child: CustomPaint(
                  painter: _BlockPainter(
                    color: ground,
                    radius: part.corners.control,
                    left: part.direction == TextDirection.ltr ? begins : ends,
                    right: part.direction == TextDirection.ltr ? ends : begins,
                  ),
                ),
              ),
            Positioned.fill(
              child: WePressable(
                minSize: Size.zero,
                child: WeSurface(
                  face: part.face(
                    WeFace(
                      fill: chosen ? c.accent : const Color(0x00000000),
                      veil: chosen ? part.mask : part.veil,
                      radius: part.corners.control,
                      focusGap: chosen ? 2 : -2,
                    ),
                    rim: false,
                  ),
                  child: Center(child: Text(day.label, style: figure)),
                ),
              ),
            ),
            // Today: a dot under its figure.
            if (day.isToday)
              Positioned(
                bottom: 6,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ink.withValues(alpha: ink.a / 2),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A day's share of the block behind a span of days. It reaches half a pixel
// into the next day, so that no seam shows between two.
class _BlockPainter extends CustomPainter {
  const _BlockPainter({
    required this.color,
    required this.radius,
    required this.left,
    required this.right,
  });

  final Color color;
  final double radius;

  // Whether the block ends at that side.
  final bool left, right;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromLTRBAndCorners(
      left ? 0 : -0.5,
      0,
      right ? size.width : size.width + 0.5,
      size.height,
      topLeft: Radius.circular(left ? radius : 0),
      bottomLeft: Radius.circular(left ? radius : 0),
      topRight: Radius.circular(right ? radius : 0),
      bottomRight: Radius.circular(right ? radius : 0),
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.left != left ||
      old.right != right;
}
