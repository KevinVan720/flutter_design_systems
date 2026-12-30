import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pickers.dart';
import 'well.dart';
import 'named_ranges.dart';

/// The days from [start] to [end], both of them in it.
///
/// {@category Inputs}
@immutable
class HyperDateRange {
  /// The days from [start] to [end].
  const HyperDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is HyperDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'HyperDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A month of days to choose one from, or a span of them.
///
/// Arrow keys go through the days, Page Up and Page Down through the months.
///
/// ```dart
/// HyperCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperCalendar extends StatefulWidget {
  /// A month to choose one day from.
  const HyperCalendar({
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
  const HyperCalendar.range({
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
  final HyperDateRange? selectedRange;

  /// Called with the span once both its ends are chosen; null turns the
  /// calendar off.
  final ValueChanged<HyperDateRange>? onRangeChanged;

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

  /// Its look over [HyperThemeData.calendarStyle]: the feel, the chosen
  /// day's face and the figures.
  final HyperStyle? style;

  final bool _range;

  @override
  State<HyperCalendar> createState() => _HyperCalendarState();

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
        DiagnosticsProperty<HyperDateRange>(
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperCalendarState extends State<HyperCalendar> {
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
  void didUpdateWidget(HyperCalendar old) {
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
      widget.onRangeChanged?.call(HyperDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendar = HyperMonths(
      controller: _controller,
      months: widget.months,
      autofocus: widget.autofocus,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : HyperNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: HyperMonths.widthOf(context, months: widget.months),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// The months of [controller], drawn. Not exported.
class HyperMonths extends StatefulWidget {
  /// The months of [controller].
  const HyperMonths({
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

  /// Its look over [HyperThemeData.calendarStyle].
  final HyperStyle? style;

  static const double _gap = 24;

  /// How wide [months] of them are at their widest: on a phone as wide as the
  /// page.
  static double widthOf(BuildContext context, {int months = 1}) {
    final window = MediaQuery.sizeOf(context).width;
    if (window < 480) return window;
    return months * dayOf(context) * 7 + (months - 1) * _gap;
  }

  /// How wide a day is here.
  static double dayOf(BuildContext context) {
    final given = context.dependOnInheritedWidgetOfExactType<HyperDayWidth>();
    final own = _ownDayOf(context);
    if (given == null) return own;
    return given.exact ? given.width : math.max(own, given.width);
  }

  static double _ownDayOf(BuildContext context) =>
      (_onTouch(context) ? 49.0 : 42.0) + math.max(0, _figures(context) - 18);

  static bool _onTouch(BuildContext context) =>
      RawTapTargets.of(context).inputOn() == RawInput.touch;

  // Seven days have to fit a phone, so past 130 % the figures stay as they are.
  static double _figures(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(17);

  @override
  State<HyperMonths> createState() => _HyperMonthsState();
}

/// How wide a day is in the calendars under it: under a field the days spread
/// as wide as the field. Not exported.
class HyperDayWidth extends InheritedWidget {
  /// Days at least [width] wide in [child]; just as wide when [exact].
  const HyperDayWidth({
    super.key,
    required this.width,
    this.exact = false,
    required super.child,
  });

  /// The width of a day.
  final double width;

  /// Whether a day is [width] wide also where its own is more.
  final bool exact;

  /// How wide seven such days are at [context]: what else opens under a field
  /// is as wide as a month. 0 where a day has its own width.
  static double weekOf(BuildContext context) =>
      7 *
      (context.dependOnInheritedWidgetOfExactType<HyperDayWidth>()?.width ?? 0);

  @override
  bool updateShouldNotify(HyperDayWidth old) =>
      width != old.width || exact != old.exact;
}

class _HyperMonthsState extends State<HyperMonths> {
  static const double _names = 28;

  // How high the wheels for the month and the year are; null while the days
  // show. They keep the days' height, so that nothing moves.
  double? _wheels;

  RawCalendarController get controller => widget.controller;

  int get months => widget.months;

  // From one week to the next: wide apart on a phone held upright, as long as
  // six weeks leave room for what stands round them.
  static double _weekOf(BuildContext context) {
    final day = HyperMonths._ownDayOf(context);
    return HyperMonths._onTouch(context) &&
            MediaQuery.sizeOf(context).height >= 760
        ? math.max(day, 64)
        : day;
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

  void _turnWheels(double week, int firstWeekday) => setState(
    () => _wheels = _wheels == null
        ? controller.weeksOf(controller.month, firstWeekday).length * week +
              _names
        : null,
  );

  Widget _build(BuildContext context) {
    final layers = [widget.style, HyperTheme.of(context).calendarStyle];
    final part = HyperPart(context, layers, const {});
    final words = RawWidgetsLocalizations.of(context);
    final day = HyperMonths.dayOf(context);
    final week = _weekOf(context);
    final wheels = _wheels;
    void turn() => _turnWheels(week, words.firstDayOfWeek);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: HyperMonths.widthOf(context, months: months),
      ),
      child: wheels != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => _head(
                    part,
                    words.formatMonthYear(controller.month),
                    onTurn: turn,
                  ),
                ),
                SizedBox(
                  height: wheels,
                  child: Center(child: _monthAndYear(words, wheels)),
                ),
              ],
            )
          : RawCalendarDatePicker(
              controller: controller,
              months: months,
              autofocus: widget.autofocus,
              onChanged: widget.onChanged,
              // Where seven days do not fit, a finger still finds each.
              minDayWidth: math.min(day, 44),
              showOutsideDays: false,
              headerBuilder: (context, header) {
                final place = _placeOf(header.month);
                final turns = months == 1;
                // Months side by side share one pair of arrows: back over the
                // first, on over the last.
                final head = _head(
                  part,
                  header.label,
                  back: place <= 0
                      ? HyperFieldButton(
                          icon: const HyperIcon(HyperIcons.chevronStart),
                          semanticLabel: words.previousMonthTooltip,
                          onPressed: header.previous,
                        )
                      : null,
                  on: place >= months - 1
                      ? HyperFieldButton(
                          icon: const HyperIcon(HyperIcons.chevronEnd),
                          semanticLabel: words.nextMonthTooltip,
                          onPressed: header.next,
                        )
                      : null,
                  onTurn: turns ? turn : null,
                );
                // A name that is a button names only itself: the days, which
                // take the focus together, get theirs here.
                return turns
                    ? Semantics(label: header.label, child: head)
                    : head;
              },
              weekdayBuilder: (context, weekday, label) => SizedBox(
                height: _names,
                child: Center(
                  child: Text(
                    words.formatNarrowWeekday(weekday),
                    semanticsLabel: label,
                    style: part.theme.textTheme.secondary.copyWith(
                      fontSize: 12.5,
                      height: 1.3,
                      color: part.colors.inkMuted,
                    ),
                  ),
                ),
              ),
              monthsBuilder: (context, list) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HyperMonths._gap,
                children: [for (final month in list) Expanded(child: month)],
              ),
              dayBuilder: (context, details, states) => _day(
                HyperPart(context, layers, {
                  ...states,
                  if (!details.enabled) WidgetState.disabled,
                }),
                details,
                math.min(day, 44) - 4,
                week,
              ),
            ),
    );
  }

  // The month's name in the middle, an arrow over the first day and one over
  // the last. The name opens the wheels.
  Widget _head(
    HyperPart part,
    String label, {
    Widget? back,
    Widget? on,
    VoidCallback? onTurn,
  }) {
    final style = part.text(
      part.theme.textTheme.body,
      part.ink(part.colors.ink),
    );
    final name = Text(label, textAlign: TextAlign.center, style: style);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(child: Center(child: back)),
            Expanded(
              flex: 5,
              child: Center(
                child: onTurn == null
                    ? name
                    : _MonthButton(
                        name: name,
                        isOpen: _wheels != null,
                        onPressed: onTurn,
                      ),
              ),
            ),
            Expanded(child: Center(child: on)),
          ],
        ),
      ),
    );
  }

  // Two wheels, in the order the reader writes a month and a year.
  Widget _monthAndYear(RawWidgetsLocalizations words, double height) {
    final month = controller.month;
    final first = controller.firstDate.year;
    final years = controller.lastDate.year - first + 1;
    final yearFirst = words
        .formatMonthYear(month)
        .startsWith(words.formatYear(month));
    final columns = [
      HyperWheelColumn(
        itemCount: 12,
        itemLabel: (index) => words.formatMonth(DateTime(2024, index + 1)),
      ),
      HyperWheelColumn(
        itemCount: years,
        itemLabel: (index) => words.formatYear(DateTime(first + index)),
      ),
    ];
    final turned = [month.month - 1, month.year - first];
    return HyperWheelPicker(
      semanticLabel: words.selectYearSemanticsLabel,
      visibleItemCount: height < 228 ? 3 : 5,
      autofocus: true,
      style: widget.style,
      columns: yearFirst ? columns.reversed.toList() : columns,
      selection: yearFirst ? turned.reversed.toList() : turned,
      onChanged: (rows) {
        final [m, y] = yearFirst ? rows.reversed.toList() : rows;
        // The calendar has no month before its first or after its last.
        final to = DateTime(first + y, m + 1);
        final low = DateTime(first, controller.firstDate.month);
        final high = DateTime(
          controller.lastDate.year,
          controller.lastDate.month,
        );
        final next = to.isBefore(low)
            ? low
            : to.isAfter(high)
            ? high
            : to;
        setState(() => controller.turn(_placeOf(next)));
      },
    );
  }

  // A day: [size] is its face, [week] the height it stands in.
  Widget _day(
    HyperPart part,
    RawCalendarDayDetails day,
    double size,
    double week,
  ) {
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
    final ink = part.isDisabled
        ? c.inkOff
        : chosen
        ? part.onAccent
        : c.ink;
    final face = HyperFace(
      fill: part.accent.withValues(alpha: chosen ? 1 : 0),
      radius: 9,
      smooth: HyperFace.softer,
    );
    final above = (week - size) / 2;
    return SizedBox(
      height: week,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (before || after)
            Positioned.fill(
              top: above,
              bottom: above,
              child: CustomPaint(
                painter: _BandPainter(
                  color: part.accent.withValues(alpha: 0.14),
                  left: part.direction == TextDirection.ltr ? before : after,
                  right: part.direction == TextDirection.ltr ? after : before,
                ),
              ),
            ),
          SizedBox.square(
            dimension: size,
            child: HyperPressable(
              minSize: Size.zero,
              child: part.surface(
                face,
                rim: false,
                foreground: ink,
                builder: (context, ink) => Center(
                  child: Text(
                    day.label,
                    style: part.text(
                      part.theme.textTheme.body.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Today: a dot under its figure.
          if (day.isToday)
            Positioned(
              bottom: above + 3,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: chosen ? part.onAccent : part.accent,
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

// The name of the month, which opens the wheels for it and the year.
class _MonthButton extends StatelessWidget {
  const _MonthButton({
    required this.name,
    required this.isOpen,
    required this.onPressed,
  });

  final Widget name;
  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    expanded: isOpen,
    semanticHint: RawWidgetsLocalizations.of(context).selectYearSemanticsLabel,
    builder: (context, states, _) {
      final part = HyperPart(context, [
        HyperTheme.of(context).calendarStyle,
      ], states);
      return HyperPressable(
        child: part.surface(
          HyperFace(
            fill: part.colors.wash.withValues(alpha: 0),
            radius: 12,
            smooth: HyperFace.softer,
          ),
          rim: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Flexible(child: name),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: CustomPaint(
                    size: const Size(10, 6),
                    painter: _PointPainter(part.ink(part.colors.ink)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// A small filled point, down.
class _PointPainter extends CustomPainter {
  const _PointPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_PointPainter old) => old.color != color;
}

// A day's share of the band behind a span of days. Its ends are hard, so that
// no seam shows between two.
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
      left ? 0 : size.width / 2,
      0,
      right ? size.width : size.width / 2,
      size.height,
    ),
    Paint()
      ..color = color
      ..isAntiAlias = false,
  );

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.left != left || old.right != right;
}
