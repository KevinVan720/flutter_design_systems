import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'well.dart';
import 'named_ranges.dart';

/// The days from [start] to [end], both of them in it.
///
/// {@category Inputs}
@immutable
class NothingDateRange {
  /// The days from [start] to [end].
  const NothingDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is NothingDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'NothingDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A month of days to choose one from, or a span of them; the chosen day is
/// a filled disc, and today has a dot under it.
///
/// Arrow keys go through the days, Page Up and Page Down through the months.
///
/// ```dart
/// NothingCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingCalendar extends StatefulWidget {
  /// A month to choose one day from.
  const NothingCalendar({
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
  const NothingCalendar.range({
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
  final NothingDateRange? selectedRange;

  /// Called with the span once both its ends are chosen; null turns the
  /// calendar off.
  final ValueChanged<NothingDateRange>? onRangeChanged;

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

  /// Its look over [NothingThemeData.calendarStyle]: the disc of the
  /// chosen day and the figures.
  final NothingStyle? style;

  final bool _range;

  @override
  State<NothingCalendar> createState() => _NothingCalendarState();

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
        DiagnosticsProperty<NothingDateRange>(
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingCalendarState extends State<NothingCalendar> {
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
  void didUpdateWidget(NothingCalendar old) {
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
      widget.onRangeChanged?.call(NothingDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendar = NothingMonths(
      controller: _controller,
      months: widget.months,
      autofocus: widget.autofocus,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : NothingNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: NothingMonths.widthOf(context, months: widget.months),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// Round months that take all the width they are given, their days spread over
/// it: those under a field on a phone. Not exported.
class NothingSpread extends InheritedWidget {
  /// Spreads the months in [child].
  const NothingSpread({super.key, required super.child});

  /// Whether the months at [context] are spread.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingSpread>() != null;

  @override
  bool updateShouldNotify(NothingSpread oldWidget) => false;
}

/// The months of [controller], drawn. Not exported.
class NothingMonths extends StatelessWidget {
  /// The months of [controller].
  const NothingMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.autofocus = false,
    this.onChanged,
    this.dense = false,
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

  /// Whether its days stand as close as in a dialog.
  final bool dense;

  /// Its look over [NothingThemeData.calendarStyle].
  final NothingStyle? style;

  static const double _gap = 24;

  /// How wide [months] of them are at their widest: on a phone as wide as the
  /// page.
  static double widthOf(BuildContext context, {int months = 1}) {
    final window = MediaQuery.sizeOf(context).width;
    if (window < 480) return window;
    return months * dayOf(context) * 7 + (months - 1) * _gap;
  }

  /// How wide a day is here.
  static double dayOf(BuildContext context, {bool dense = false}) {
    // Seven days have to fit a phone, so past 130 % the figures stay as they
    // are.
    final figures = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3)
        .scale(15);
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final least = !touch
        ? 38.0
        : dense
        ? 40.0
        : 44.0;
    return least + math.max(0, figures - 17);
  }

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
    final layers = [style, NothingTheme.of(context).calendarStyle];
    final part = NothingPart(context, layers, const {});
    final c = part.colors;
    final text = part.type;
    final words = RawWidgetsLocalizations.of(context);
    final day = dayOf(context, dense: dense);
    final widest = dense
        ? months * day * 7 + (months - 1) * _gap
        : widthOf(context, months: months);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: NothingSpread.of(context) ? double.infinity : widest,
      ),
      child: RawCalendarDatePicker(
        controller: controller,
        months: months,
        autofocus: autofocus,
        onChanged: onChanged,
        showOutsideDays: false,
        // Where seven days do not fit, a finger still finds each.
        minDayWidth: math.min(day, 44),
        headerBuilder: (context, header) {
          final place = _placeOf(header.month);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 44),
                  child: Text(
                    header.label,
                    textAlign: TextAlign.center,
                    style: part.text(text.label, part.ink(c.ink)),
                  ),
                ),
                // Months side by side share one pair of arrows: back over the
                // first, on over the last.
                Row(
                  children: [
                    if (place <= 0)
                      NothingFieldButton(
                        icon: const NothingIcon(NothingIcons.chevronStart),
                        semanticLabel: words.previousMonthTooltip,
                        onPressed: header.previous,
                      ),
                    const Spacer(),
                    // A middle one keeps the room of one, so that the weeks stand level.
                    if (place > 0 || months == 1)
                      Visibility(
                        visible: place == months - 1,
                        maintainState: true,
                        maintainAnimation: true,
                        maintainSize: true,
                        child: NothingFieldButton(
                          icon: const NothingIcon(NothingIcons.chevronEnd),
                          semanticLabel: words.nextMonthTooltip,
                          onPressed: header.next,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
        weekdayBuilder: (context, weekday, label) => SizedBox(
          height: 28,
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
          NothingPart(context, layers, {
            ...states,
            if (!details.enabled) WidgetState.disabled,
          }),
          details,
          day,
        ),
      ),
    );
  }

  Widget _day(NothingPart part, RawCalendarDayDetails day, double size) {
    final c = part.colors;
    final chosen =
        day.selected || day.isRangeStart || day.isRangeEnd || day.isPreviewEnd;
    final whole = switch (controller.selectedRange) {
      RawDateRange(:final start, :final end?) => start != end,
      _ => false,
    };
    final before = (day.inRange || day.inPreview) && !day.isRangeStart;
    final after =
        (day.inRange || day.inPreview) &&
        !day.isRangeEnd &&
        !day.isPreviewEnd &&
        (whole || day.inPreview || !day.isRangeStart);
    final face = NothingFace(
      fill: chosen ? part.overSolid(c.main) : part.veil,
      radius: part.corners.control,
    );
    return SizedBox(
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (before || after)
            Positioned.fill(
              top: 2,
              bottom: 2,
              child: CustomPaint(
                painter: _BandPainter(
                  color: c.disc,
                  left: part.direction == TextDirection.ltr ? before : after,
                  right: part.direction == TextDirection.ltr ? after : before,
                ),
              ),
            ),
          SizedBox.square(
            dimension: dense ? size : size - 4,
            child: NothingPressable(
              minSize: Size.zero,
              child: NothingSurface(
                face: part.face(face, rim: false),
                child: Center(
                  child: NothingTurn(
                    part: part,
                    on: chosen,
                    builder: (context, part, on) => Text(
                      day.label,
                      style: part.text(
                        (dense ? part.type.secondary : part.type.body).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        part.isDisabled
                            ? c.inkFaint
                            : on
                            ? c.onMain
                            : c.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Today: a red dot under its figure.
          if (day.isToday)
            Positioned(
              bottom: 6,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.danger,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 4),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// A day's share of the band behind a span of days. It reaches half a pixel
// into the next day, so that no seam shows between two.
class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.color,
    required this.left,
    required this.right,
  });

  final Color color;
  final bool left, right;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(
      left ? -0.5 : size.width / 2,
      0,
      right ? size.width + 0.5 : size.width / 2,
      size.height,
    ),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.left != left || old.right != right;
}
