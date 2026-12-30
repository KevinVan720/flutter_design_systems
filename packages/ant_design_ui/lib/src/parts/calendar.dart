import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'named_ranges.dart';
import 'outset.dart';

/// A range of days, from [start] to [end], including both.
///
/// {@category Inputs}
@immutable
class AntDateRange {
  /// The days from [start] to [end].
  const AntDateRange({required this.start, required this.end});

  /// The first day.
  final DateTime start;

  /// The last day.
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      other is AntDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'AntDateRange($start, $end)';
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// A month to choose a day from, or a range of days with [AntCalendar.range].
///
/// The arrow keys move between the days, Page Up and Page Down between the
/// months.
///
/// ```dart
/// AntCalendar(
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   selectedDate: day,
///   onDateChanged: (next) => setState(() => day = next),
/// )
/// ```
///
/// {@category Inputs}
class AntCalendar extends StatefulWidget {
  /// A calendar to choose one day.
  const AntCalendar({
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
       namedRanges = const [],
       onRangeChanged = null,
       _range = false;

  /// A calendar to choose a range, with a press on its first day and one on its
  /// last.
  const AntCalendar.range({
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

  /// The selected day; null for none.
  final DateTime? selectedDate;

  /// Called with the selected day; null disables it.
  final ValueChanged<DateTime>? onDateChanged;

  /// The selected range; null for none.
  final AntDateRange? selectedRange;

  /// Called with the range when both days are selected; null disables it.
  final ValueChanged<AntDateRange>? onRangeChanged;

  /// The day marked as today; the device's date when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months are side by side.
  final int months;

  /// Ranges to choose by name, such as "Last 7 days", beside or above the
  /// months.
  final List<RawNamedDateRange> namedRanges;

  /// Whether a day takes the focus when it first appears.
  final bool autofocus;

  /// The style of the days, over [AntThemeData.calendarStyle]. A
  /// `backgroundColor` that isn't set per state is for every day.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `padding`, `minimumSize` and
  /// `mouseCursor`.
  final AntStyle? style;

  final bool _range;

  @override
  State<AntCalendar> createState() => _AntCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(DiagnosticsProperty<AntDateRange>('selectedRange', selectedRange))
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntCalendarState extends State<AntCalendar> {
  late RawCalendarController _controller = _make();

  bool get _enabled => widget._range
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  RawCalendarController _make() => _SixWeeks(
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
  void didUpdateWidget(AntCalendar old) {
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
      widget.onRangeChanged?.call(AntDateRange(start: start, end: end));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Seven days have to fit a phone, so past 130 % the figures stay as they
    // are.
    const most = 1.3;
    final part = AntPart(context, const [], const {});
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: most);
    final day = part.isMobile
        ? null
        : part.metrics.controlHeightSmall * scaler.scale(14) / 14;
    final whole = day == null
        ? null
        : widget.months * (day * 1.5 * 7 + 2 * _side(part));
    final calendar = MediaQuery.withClampedTextScaling(
      maxScaleFactor: most,
      child: SizedBox(
        width: whole,
        child: Builder(builder: (context) => _build(context, day)),
      ),
    );
    return widget.namedRanges.isEmpty
        ? calendar
        : AntNamedRanges(
            controller: _controller,
            ranges: widget.namedRanges,
            months: widget.months,
            width: whole,
            onChanged: (range) => _changed(range.end!),
            calendar: calendar,
          );
  }

  static double _side(AntPart part) => part.metrics.base + 2;

  // A computer's days are squares of the side [day]; a phone's fill the width.
  Widget _build(BuildContext context, double? day) {
    final layers = [widget.style, AntTheme.of(context).calendarStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final phone = day == null;
    final side = phone ? 8.0 : _side(part);
    return _Margin(
      head: phone ? 38 : 41,
      padding: phone
          ? const EdgeInsets.fromLTRB(8, 0, 8, 4)
          : EdgeInsets.fromLTRB(side, 0, side, part.metrics.xs),
      child: RawCalendarDatePicker(
        controller: _controller,
        months: widget.months,
        autofocus: widget.autofocus,
        onChanged: _changed,
        minDayWidth: 0,
        headerBuilder: (context, header) => Padding(
          padding: EdgeInsets.only(bottom: phone ? 0 : part.metrics.xs),
          child: AntOutset(
            start: side,
            end: side,
            child: _Head(part, header, _controller, months: widget.months),
          ),
        ),
        weekdayBuilder: (context, weekday, label) => phone
            ? Container(
                height: 45,
                margin: const EdgeInsets.only(bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // The line goes from edge to edge.
                    Positioned(
                      left: -side,
                      right: -side,
                      bottom: 0,
                      child: AntHairline(color: c.border),
                    ),
                    _weekday(part, words.formatShortWeekday(weekday)),
                  ],
                ),
              )
            : SizedBox(
                height: day + 12,
                child: Center(
                  child: _weekday(part, words.formatShortWeekday(weekday)),
                ),
              ),
        monthsBuilder: (context, list) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2 * side,
          children: [for (final month in list) Expanded(child: month)],
        ),
        dayBuilder: (context, details, states) {
          final part = AntPart(context, layers, {
            ...states,
            if (!details.enabled) WidgetState.disabled,
          });
          return phone
              ? _phoneDay(part, details, words)
              : _day(part, details, words, day);
        },
      ),
    );
  }

  static Widget _weekday(AntPart part, String words) => Text(
    words,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.visible,
    style: part.type.base.copyWith(height: 1, color: part.colors.text),
  );

  Widget _day(
    AntPart part,
    RawCalendarDayDetails day,
    RawWidgetsLocalizations words,
    double size,
  ) {
    final c = part.colors;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final chosen = (day.selected || isStart || isEnd) && day.inMonth;
    final whole = switch (_controller.selectedRange) {
      RawDateRange(:final start, :final end?) => start != end,
      _ => false,
    };
    final banded =
        (day.inRange || day.inPreview) &&
        day.inMonth &&
        (whole || day.inPreview);
    final off = part.isDisabled;
    final corner = Radius.circular(part.corners.sm);
    final joins = banded && chosen;
    final face = AntFace(
      fill: chosen && !off
          ? c.primary.base
          : chosen
          ? c.fill
          : (part.isHovered || part.isPressed) && !off
          ? c.fillTertiary
          : c.fillTertiary.withValues(alpha: 0),
      line: day.isToday && day.inMonth && !chosen
          ? (off ? c.textQuaternary : c.primary.base)
          : null,
      corners: BorderRadiusDirectional.horizontal(
        start: joins && isEnd ? Radius.zero : corner,
        end: joins && isStart ? Radius.zero : corner,
      ).resolve(part.direction),
    );
    final ink = part.ink(
      chosen && !off
          ? c.onSolid
          : off || !day.inMonth
          ? c.textQuaternary
          : c.text,
    );
    final box = AntPressable(
      minSize: Size.zero,
      child: part.surface(
        face,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Text(
              words.formatDecimal(day.date.day),
              maxLines: 1,
              style: part.text(part.type.base.copyWith(height: 1), ink),
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      height: size + 12,
      child: CustomPaint(
        painter: _Band(
          color: banded
              ? c.primary.bg
              : off
              ? c.fillTertiary
              : null,
          height: size,
          fromStart: banded && isStart ? 0.5 : 0,
          toEnd: banded && isEnd ? 0.5 : 1,
          leftToRight: part.direction == TextDirection.ltr,
        ),
        child: Center(child: box),
      ),
    );
  }

  Widget _phoneDay(
    AntPart part,
    RawCalendarDayDetails day,
    RawWidgetsLocalizations words,
  ) {
    final c = part.colors;
    final isStart = day.isRangeStart;
    final isEnd = day.isRangeEnd || day.isPreviewEnd;
    final chosen =
        day.inMonth &&
        (day.selected || isStart || isEnd || day.inRange || day.inPreview);
    final off = part.isDisabled || !day.inMonth;
    final corner = Radius.circular(part.corner(4));
    final open = day.inRange || day.inPreview;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      // Under the days' own colour, on whole pixels: a week's band is one piece.
      child: CustomPaint(
        painter: _Band(
          color: chosen && open ? c.primary.base : null,
          height: 48,
          fromStart: isStart ? 0.5 : 0,
          toEnd: isEnd ? 0.5 : 1,
          leftToRight: part.direction == TextDirection.ltr,
        ),
        child: part.surface(
          AntFace(
            fill: chosen ? c.primary.base : c.primary.base.withValues(alpha: 0),
            corners: BorderRadiusDirectional.horizontal(
              start: chosen && (isStart || !open) ? corner : Radius.zero,
              end: chosen && (isEnd || !open) ? corner : Radius.zero,
            ).resolve(part.direction),
            focusGap: -3,
          ),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                words.formatDecimal(day.date.day),
                maxLines: 1,
                style: part.text(
                  part.type.large.copyWith(fontSize: 18, height: 1),
                  part.ink(
                    off
                        ? c.textQuaternary
                        : chosen
                        ? c.onSolid
                        : day.isToday
                        ? c.primary.base
                        : c.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A month always shows six weeks, so that the panel keeps its height.
class _SixWeeks extends RawCalendarController {
  _SixWeeks({
    required super.firstDate,
    required super.lastDate,
    super.mode,
    super.selectedDate,
    super.selectedRange,
    super.currentDate,
    super.selectable,
  });

  @override
  List<List<DateTime>> weeksOf(DateTime month, int firstWeekday) {
    final weeks = [...super.weeksOf(month, firstWeekday)];
    while (weeks.length < 6) {
      final last = weeks.last.last;
      weeks.add([
        for (var i = 1; i <= 7; i++)
          DateTime(last.year, last.month, last.day + i),
      ]);
    }
    return weeks;
  }
}

// The band behind the days of a span, or behind days that can't be chosen.
class _Band extends CustomPainter {
  const _Band({
    required this.color,
    required this.height,
    required this.fromStart,
    required this.toEnd,
    required this.leftToRight,
  });

  final Color? color;
  final double height, fromStart, toEnd;
  final bool leftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final own = color;
    if (own == null) return;
    final left = leftToRight ? fromStart : 1 - toEnd;
    final right = leftToRight ? toEnd : 1 - fromStart;
    canvas.drawRect(
      Rect.fromLTRB(
        left * size.width,
        (size.height - height) / 2,
        right * size.width,
        (size.height + height) / 2,
      ),
      Paint()
        ..color = own
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_Band old) =>
      old.color != color ||
      old.height != height ||
      old.fromStart != fromStart ||
      old.toEnd != toEnd ||
      old.leftToRight != leftToRight;
}

// The room round the days. The arrows over them stand out into it, and take
// presses there too.
class _Margin extends Padding {
  const _Margin({
    required this.head,
    required super.padding,
    required Widget super.child,
  });

  // How high the row of the arrows is.
  final double head;

  @override
  RenderPadding createRenderObject(BuildContext context) => _RenderMargin(
    head: head,
    padding: padding,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    super.updateRenderObject(context, renderObject as RenderPadding);
    (renderObject as _RenderMargin).head = head;
  }
}

class _RenderMargin extends RenderPadding {
  _RenderMargin({
    required this.head,
    required super.padding,
    super.textDirection,
  });

  double head;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final box = child;
    if (box == null || position.dy >= head) {
      return super.hitTestChildren(result, position: position);
    }
    final at = position - (box.parentData! as BoxParentData).offset;
    return antHit(
      result,
      box,
      Offset(at.dx.clamp(0, box.size.width - 0.1), at.dy),
    );
  }
}

// The month's name between the arrows, which go by a year and by a month.
class _Head extends StatelessWidget {
  const _Head(this.part, this.header, this.controller, {required this.months});

  final AntPart part;
  final RawCalendarHeaderDetails header;
  final RawCalendarController controller;
  final int months;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final phone = part.isMobile;
    final c = part.colors;
    final first = controller.month;
    final place =
        (header.month.year - first.year) * 12 +
        header.month.month -
        first.month;
    bool within(int by) {
      final to = DateTime(first.year, first.month + by);
      final low = DateTime(
        controller.firstDate.year,
        controller.firstDate.month,
      );
      return !to.isBefore(low) &&
          !DateTime(
            to.year,
            to.month + months - 1,
          ).isAfter(controller.lastDate);
    }

    Widget arrow(int by) {
      final back = by < 0;
      final single = by.abs() == 1;
      final VoidCallback? go = single
          ? (back ? header.previous : header.next)
          : within(by)
          ? () => controller.turn(by)
          : null;
      return _Arrow(
        back: back,
        twice: !single,
        label: single
            ? (back ? words.previousMonthTooltip : words.nextMonthTooltip)
            : words.formatYear(DateTime(header.month.year + by.sign)),
        onPressed: go,
      );
    }

    final name = Text(
      header.label,
      textAlign: TextAlign.center,
      style: phone
          ? part.text(part.type.large.copyWith(fontSize: 18, height: 1), c.text)
          : part.type.base.copyWith(
              fontWeight: FontWeight.w600,
              color: c.text,
              height: 1,
            ),
    );
    final row = Row(
      children: [
        // Months side by side share their arrows: back over the first, on over
        // the last.
        if (place <= 0) ...[arrow(-12), arrow(-1)],
        Expanded(child: name),
        if (place >= months - 1) ...[arrow(1), arrow(12)],
      ],
    );
    return phone
        ? Padding(padding: const EdgeInsets.only(top: 4), child: row)
        : Container(
            constraints: const BoxConstraints(minHeight: 41),
            padding: EdgeInsets.symmetric(horizontal: part.metrics.xs),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.split)),
            ),
            child: row,
          );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.back,
    required this.twice,
    required this.label,
    required this.onPressed,
  });

  final bool back, twice;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    mouseCursor: AntPart.cursor(const [], enabled: onPressed != null),
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      if (part.isMobile) {
        return AntPressable(
          minSize: Size.zero,
          child: part.surface(
            AntFace(radius: part.corners.sm, focusGap: -2),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 7),
              child: twice
                  ? CustomPaint(
                      size: const Size.square(22),
                      painter: _Chevrons(
                        color: part.isDisabled
                            ? c.textQuaternary
                            : c.primary.base,
                        left: back == (part.direction == TextDirection.ltr),
                        side: 11,
                        width: 1.4,
                        twice: true,
                      ),
                    )
                  : AntIcon(
                      back ? AntMarks.left : AntMarks.right,
                      size: 22,
                      color: part.isDisabled
                          ? c.textQuaternary
                          : c.primary.base,
                    ),
            ),
          ),
        );
      }
      return AntPressable(
        minSize: Size.zero,
        child: Opacity(
          opacity: part.isDisabled ? 0.25 : 1,
          child: part.surface(
            AntFace(radius: part.corners.sm, focusGap: -4),
            child: CustomPaint(
              painter: _Chevrons(
                color: part.isHovered || part.isPressed
                    ? c.text
                    : c.textTertiary,
                left: back == (part.direction == TextDirection.ltr),
                side: 7,
                width: 1.5,
                twice: twice,
              ),
              size: const Size(22.4, 40),
            ),
          ),
        ),
      );
    },
  );
}

// One corner of a turned square, or two of them.
class _Chevrons extends CustomPainter {
  const _Chevrons({
    required this.color,
    required this.left,
    required this.side,
    required this.width,
    required this.twice,
  });

  final Color color;
  final bool left, twice;
  final double side, width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    // Half the diagonal of the square.
    final arm = (side - width / 2) * 0.7071;
    canvas.translate(size.width / 2, size.height / 2);
    if (!left) canvas.scale(-1, 1);
    void one(double tip) => canvas.drawPath(
      Path()
        ..moveTo(tip + arm, -arm)
        ..lineTo(tip, 0)
        ..lineTo(tip + arm, arm),
      paint,
    );
    final from = -side * 0.7071 + width * 0.7071;
    one(from);
    if (twice) one(from + 4 * 1.4142);
  }

  @override
  bool shouldRepaint(_Chevrons old) =>
      old.color != color ||
      old.left != left ||
      old.twice != twice ||
      old.side != side ||
      old.width != width;
}
