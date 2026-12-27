import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'named_ranges.dart';

/// The days from [start] to [end], both of them in it.
///
/// {@category Inputs}
@immutable
class SpectrumDateRange {
  /// The days from [start] to [end].
  const SpectrumDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is SpectrumDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SpectrumDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A month of days to choose one from, or a span of them; the chosen day is
/// a filled disc, and today has a dot under it.
///
/// Arrow keys go through the days, Page Up and Page Down through the months.
///
/// ```dart
/// SpectrumCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumCalendar extends StatefulWidget {
  /// A month to choose one day from.
  const SpectrumCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.selectedDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.autofocus = false,
    this.style,
  }) : selectedRange = null,
       onRangeChanged = null,
       namedRanges = const [],
       _range = false;

  /// A month to choose a span of days from: one press on its first day, one on
  /// its last.
  const SpectrumCalendar.range({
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
  final SpectrumDateRange? selectedRange;

  /// Called with the span once both its ends are chosen; null turns the
  /// calendar off.
  final ValueChanged<SpectrumDateRange>? onRangeChanged;

  /// The day marked as today; the device's when null.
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

  /// Its look over [SpectrumThemeData.calendarStyle]: the disc of the
  /// chosen day and the figures.
  final SpectrumStyle? style;

  final bool _range;

  @override
  State<SpectrumCalendar> createState() => _SpectrumCalendarState();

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
        DiagnosticsProperty<SpectrumDateRange>(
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumCalendarState extends State<SpectrumCalendar> {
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
  void didUpdateWidget(SpectrumCalendar old) {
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
      widget.onRangeChanged?.call(SpectrumDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    final calendar = SpectrumMonths(
      controller: _controller,
      months: widget.months,
      autofocus: widget.autofocus,
      onChanged: _changed,
      style: widget.style,
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : SpectrumNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: SpectrumMonths.widthOf(context, months: widget.months),
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }
}

/// The months of [controller], one or several beside one another. Not exported.
class SpectrumMonths extends StatelessWidget {
  /// The months from the one [controller] is at.
  const SpectrumMonths({
    super.key,
    required this.controller,
    this.months = 1,
    this.autofocus = false,
    this.isError = false,
    this.onChanged,
    this.style,
  });

  /// What is chosen, and the month that shows.
  final RawCalendarController controller;

  /// How many months show.
  final int months;

  /// Whether a day takes the focus at once.
  final bool autofocus;

  /// Whether what is chosen can't be.
  final bool isError;

  /// Called with a day that is chosen.
  final ValueChanged<DateTime>? onChanged;

  /// Its look over [SpectrumThemeData.calendarStyle].
  final SpectrumStyle? style;

  static const double _gap = 24;

  // The room between two days beside one another, and over one another.
  static const double _beside = 8, _under = 4;

  /// How wide [months] of them are at their widest: on a phone as wide as the
  /// page.
  static double widthOf(BuildContext context, {int months = 1}) {
    final window = MediaQuery.sizeOf(context).width;
    if (window < 480) return window;
    final day = 32 * SpectrumTheme.of(context).textTheme.scale.factor;
    return months * (7 * day + 6 * _beside) + (months - 1) * _gap;
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Seven days have to fit a phone, so past 130 % the figures stay as they
    // are.
    maxScaleFactor: 1.3,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widthOf(context, months: months)),
      child: LayoutBuilder(
        builder: (context, room) {
          final month = (room.maxWidth - (months - 1) * _gap) / months;
          final day = math.min(
            32 * SpectrumTheme.of(context).textTheme.scale.factor,
            (month - 6 * _beside) / 7,
          );
          return _build(context, day, beside: (month - 7 * day) / 6);
        },
      ),
    ),
  );

  int _placeOf(DateTime month) {
    final first = controller.month;
    return (month.year - first.year) * 12 + month.month - first.month;
  }

  // Days of the side [day], [beside] apart.
  Widget _build(BuildContext context, double day, {required double beside}) {
    final layers = [style, SpectrumTheme.of(context).calendarStyle];
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final first = words.firstDayOfWeek;
    return RawCalendarDatePicker(
      controller: controller,
      months: months,
      autofocus: autofocus,
      onChanged: onChanged,
      showOutsideDays: false,
      headerBuilder: (context, header) {
        final place = _placeOf(header.month);
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            children: [
              // Months side by side share one pair of arrows: back over the
              // first, on over the last.
              if (place <= 0)
                _arrow(
                  SpectrumIcons.chevronLeft,
                  words.previousMonthTooltip,
                  header.previous,
                ),
              Expanded(
                child: Text(
                  header.label,
                  textAlign: TextAlign.center,
                  style: part.text(part.type.title.l, part.ink(c.heading)),
                ),
              ),
              if (place >= months - 1)
                _arrow(
                  SpectrumIcons.chevronRight,
                  words.nextMonthTooltip,
                  header.next,
                ),
            ],
          ),
        );
      },
      weekdayBuilder: (context, weekday, label) => Padding(
        padding: const EdgeInsets.only(bottom: 12 - _under / 2),
        child: _inColumn(
          (weekday - first) % 7,
          SizedBox(
            width: day,
            child: Text(
              words.formatNarrowWeekday(weekday),
              textAlign: TextAlign.center,
              style: part.type.title.s,
            ),
          ),
        ),
      ),
      monthsBuilder: (context, list) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [for (final month in list) Expanded(child: month)],
      ),
      dayBuilder: (context, details, states) => _day(
        SpectrumPart(context, layers, {
          ...states,
          if (!details.enabled) WidgetState.disabled,
        }),
        details,
        words: words,
        size: day,
        beside: beside,
        column: (details.date.weekday - first) % 7,
      ),
    );
  }

  static Widget _arrow(SpectrumIconData icon, String label, VoidCallback? go) =>
      SpectrumActionButton.icon(
        icon: SpectrumIcon(icon),
        quiet: true,
        semanticLabel: label,
        onPressed: go,
      );

  // The columns are as wide as one another and the first and the last day stand
  // on the month's edges, so each stands a little further along in its own.
  static Widget _inColumn(int column, Widget child) =>
      Align(alignment: AlignmentDirectional(-1 + column / 3, 0), child: child);

  bool _isIn(RawCalendarDayDetails day) => day.inRange || day.inPreview;

  Widget _day(
    SpectrumPart part,
    RawCalendarDayDetails day, {
    required RawWidgetsLocalizations words,
    required double size,
    required double beside,
    required int column,
  }) {
    final c = part.colors;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final chosen = day.selected || isStart || isEnd;
    final whole = switch (controller.selectedRange) {
      RawDateRange(:final start, :final end?) => start != end,
      _ => false,
    };
    final banded = _isIn(day) && (whole || day.inPreview);
    final date = day.date;
    final isFirst = date.day == 1;
    final isLast = date.add(const Duration(days: 1, hours: 2)).day == 1;
    final closesStart = isStart || column == 0 || isFirst;
    final closesEnd = isEnd || column == 6 || isLast;
    final ltr = part.direction == TextDirection.ltr;
    final blue = c.palette[SpectrumHue.blue];
    final band = isError ? c.negative : blue;
    final (fill, active) = c.strongFill(isError ? c.negative : c.accent);
    final off = c.gray[100].withValues(alpha: 0);
    final face = SpectrumFace(
      fill: part.isDisabled
          ? off
          : chosen
          ? part.isActive
                ? active
                : fill
          : part.isHovered || part.isPressed
          ? banded
                ? band[500]
                : c.gray[100]
          : off,
      radius: double.infinity,
      focusGap: chosen ? 2 : -2,
    );
    final ink = part.ink(
      part.isDisabled
          ? c.disabled
          : chosen
          ? const Color(0xFFFFFFFF)
          : part.isActive
          ? c.heading
          : c.body,
    );
    // A day that is within the first and the last one and still can't be
    // chosen is struck through.
    final struck =
        part.isDisabled &&
        onChanged != null &&
        !date.isBefore(controller.firstDate) &&
        !date.isAfter(controller.lastDate);
    final disc = SizedBox.square(
      dimension: size,
      child: SpectrumPressable(
        minSize: Size.zero,
        child: part.surface(
          face,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                words.formatDecimal(date.day),
                style: part.text(part.type.body.s, ink),
              ),
              if (day.isToday)
                Positioned(
                  bottom: size / 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: part.px(4)),
                  ),
                ),
              if (struck)
                Transform.rotate(
                  angle: -16 * math.pi / 180,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: ink,
                      shape: const StadiumBorder(),
                    ),
                    child: SizedBox(width: size / 2 + 2, height: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return SizedBox(
      height: size + _under,
      child: _inColumn(
        column,
        !banded
            ? disc
            : CustomPaint(
                painter: _Band(
                  c.subtle(band),
                  closesLeft: ltr ? closesStart : closesEnd,
                  closesRight: ltr ? closesEnd : closesStart,
                  reach: beside / 2,
                ),
                foregroundPainter: _Band(
                  isError ? c.negative[900] : blue[800],
                  isEdge: true,
                  closesLeft: ltr ? closesStart : closesEnd,
                  closesRight: ltr ? closesEnd : closesStart,
                  reach: beside / 2,
                ),
                child: disc,
              ),
      ),
    );
  }
}

// A day's share of the band behind a span of days, or of its edge: round where
// the span or the week ends, and up to the next day where it goes on.
class _Band extends CustomPainter {
  const _Band(
    this.color, {
    this.isEdge = false,
    required this.closesLeft,
    required this.closesRight,
    required this.reach,
  });

  final Color color;
  final bool isEdge, closesLeft, closesRight;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    final round = Radius.circular(size.height / 2);
    final box = RRect.fromLTRBAndCorners(
      closesLeft ? 0 : -reach,
      0,
      size.width + (closesRight ? 0 : reach),
      size.height,
      topLeft: closesLeft ? round : Radius.zero,
      bottomLeft: closesLeft ? round : Radius.zero,
      topRight: closesRight ? round : Radius.zero,
      bottomRight: closesRight ? round : Radius.zero,
    );
    if (!isEdge) {
      canvas.drawRRect(box, Paint()..color = color);
      return;
    }
    // Open where the span goes on: what lies outside the day's share is cut.
    canvas
      ..save()
      ..clipRect(box.outerRect)
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          box.left + (closesLeft ? 0.5 : -2),
          0.5,
          box.right - (closesRight ? 0.5 : -2),
          size.height - 0.5,
          topLeft: closesLeft ? round : Radius.zero,
          bottomLeft: closesLeft ? round : Radius.zero,
          topRight: closesRight ? round : Radius.zero,
          bottomRight: closesRight ? round : Radius.zero,
        ),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Band old) =>
      old.color != color ||
      old.isEdge != isEdge ||
      old.closesLeft != closesLeft ||
      old.closesRight != closesRight ||
      old.reach != reach;
}
