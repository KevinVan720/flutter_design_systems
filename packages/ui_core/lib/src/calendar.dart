/// A calendar, headless: an inline month grid and its model, for a date
/// picker, a date range picker and an inline calendar.
///
/// [RawCalendarController] holds the shown month, the keyboard's day,
/// and the selection: one day, a range (first tap the start, second the
/// end, a pointer resting on a day previews the range) or several days.
/// [RawCalendarDatePicker] lays out one or more months as grids of days
/// that its day builder paints, with one tab stop: arrows move a day or a
/// week, Home and End to the week's ends, Page Up and Down a month (with
/// Shift a year), Enter or Space selects; moving off a month's edge turns
/// the page, so a range can span months, and a scroll view round the grid
/// scrolls the least that shows the day the keyboard moved to. Dates are
/// calendar days (local midnight); arithmetic goes through the day of the
/// month, so a daylight-saving change never skips or repeats a day.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/browser_menu.dart';
import 'internal/dates.dart';
import 'internal/focus_held_for.dart';
import 'internal/focus_semantics.dart';
import 'internal/key_owner.dart';
import 'localizations.dart';
import 'pressable.dart';
import 'roving_focus.dart';
import 'tap_target.dart';

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

DateTime? _earliest(Iterable<DateTime> days) =>
    days.isEmpty ? null : days.reduce((a, b) => a.isBefore(b) ? a : b);

DateTime _addMonths(DateTime d, int months) {
  final first = DateTime(d.year, d.month + months);
  final last = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day > last ? last : d.day);
}

bool _sameDay(DateTime? a, DateTime? b) =>
    a != null &&
    b != null &&
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day;

/// A range of days, [start] to [end] inclusive; [end] is null while only
/// the start is chosen.
///
/// {@category Forms & fields}
@immutable
class RawDateRange {
  /// A range from [start] to [end].
  RawDateRange(DateTime start, [DateTime? end])
    : start = dateOnly(start),
      end = end == null ? null : dateOnly(end);

  /// The first day.
  final DateTime start;

  /// The last day, or null while the range is half chosen.
  final DateTime? end;

  /// Whether both ends are chosen.
  bool get isComplete => end != null;

  /// Whether [day] is in it (its start alone while half chosen).
  bool contains(DateTime day) {
    final d = dateOnly(day);
    final e = end ?? start;
    return !d.isBefore(start) && !d.isAfter(e);
  }

  /// How many days it spans, a daylight-saving change aside.
  int get dayCount {
    final e = end ?? start;
    return DateTime.utc(
          e.year,
          e.month,
          e.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
  }

  @override
  bool operator ==(Object other) =>
      other is RawDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'RawDateRange($start, $end)';
}

/// A range with a name, which [RawNamedDateRanges] offers beside a calendar:
/// "Last 7 days". One press chooses both its ends.
///
/// Its days are counted from today, the [RawCalendarController.currentDate] a
/// test can set. A week starts on the calendar's own first day.
///
/// ```dart
/// final ranges = [
///   const RawNamedDateRange.today('Today'),
///   RawNamedDateRange.lastDays(7, 'Last 7 days'),
///   const RawNamedDateRange.thisMonth('This month'),
///   RawNamedDateRange(
///     'Since the launch',
///     (today, firstWeekday) => RawDateRange(DateTime(2026, 3, 2), today),
///   ),
/// ];
/// ```
///
/// {@category Forms & fields}
@immutable
class RawNamedDateRange {
  /// A range called [label] whose days [rangeOf] works out.
  const RawNamedDateRange(this.label, this.rangeOf);

  /// Today alone.
  const RawNamedDateRange.today(this.label) : rangeOf = _today;

  /// Yesterday alone.
  const RawNamedDateRange.yesterday(this.label) : rangeOf = _yesterday;

  /// The last [days] days, today the last of them.
  RawNamedDateRange.lastDays(int days, this.label)
    : assert(days > 0),
      rangeOf = ((today, _) => RawDateRange(_addDays(today, 1 - days), today));

  /// The whole week today is in.
  const RawNamedDateRange.thisWeek(this.label) : rangeOf = _thisWeek;

  /// The week before.
  const RawNamedDateRange.lastWeek(this.label) : rangeOf = _lastWeek;

  /// The whole month today is in.
  const RawNamedDateRange.thisMonth(this.label) : rangeOf = _thisMonth;

  /// The month before.
  const RawNamedDateRange.lastMonth(this.label) : rangeOf = _lastMonth;

  /// The whole quarter today is in, the first from January to March.
  const RawNamedDateRange.thisQuarter(this.label) : rangeOf = _thisQuarter;

  /// The quarter before.
  const RawNamedDateRange.lastQuarter(this.label) : rangeOf = _lastQuarter;

  /// The whole year today is in.
  const RawNamedDateRange.thisYear(this.label) : rangeOf = _thisYear;

  /// The year before.
  const RawNamedDateRange.lastYear(this.label) : rangeOf = _lastYear;

  /// Its name.
  final String label;

  /// Its days, from today and the day a week starts on ([DateTime.monday] …
  /// [DateTime.sunday]). The calendar cuts them to the days it offers: with
  /// today its last day, "This month" ends today.
  final RawDateRange Function(DateTime today, int firstWeekday) rangeOf;

  static RawDateRange _today(DateTime today, int _) =>
      RawDateRange(today, today);

  static RawDateRange _yesterday(DateTime today, int _) {
    final day = _addDays(today, -1);
    return RawDateRange(day, day);
  }

  static RawDateRange _week(DateTime day, int firstWeekday) {
    final first = _addDays(day, -((day.weekday - firstWeekday) % 7));
    return RawDateRange(first, _addDays(first, 6));
  }

  static RawDateRange _thisWeek(DateTime today, int firstWeekday) =>
      _week(today, firstWeekday);

  static RawDateRange _lastWeek(DateTime today, int firstWeekday) =>
      _week(_addDays(today, -7), firstWeekday);

  // The [count] months from [month] of [year] on; day 0 is the last of the
  // month before.
  static RawDateRange _months(int year, int month, int count) =>
      RawDateRange(DateTime(year, month), DateTime(year, month + count, 0));

  static int _quarterOf(DateTime day) => (day.month - 1) ~/ 3 * 3 + 1;

  static RawDateRange _thisMonth(DateTime today, int _) =>
      _months(today.year, today.month, 1);

  static RawDateRange _lastMonth(DateTime today, int _) =>
      _months(today.year, today.month - 1, 1);

  static RawDateRange _thisQuarter(DateTime today, int _) =>
      _months(today.year, _quarterOf(today), 3);

  static RawDateRange _lastQuarter(DateTime today, int _) =>
      _months(today.year, _quarterOf(today) - 3, 3);

  static RawDateRange _thisYear(DateTime today, int _) =>
      _months(today.year, 1, 12);

  static RawDateRange _lastYear(DateTime today, int _) =>
      _months(today.year - 1, 1, 12);
}

/// A range with a name as [RawNamedDateRanges.rangeBuilder] builds it.
///
/// {@category Forms & fields}
@immutable
class RawNamedDateRangeDetails {
  /// A range's details; the calendar makes them.
  const RawNamedDateRangeDetails({
    required this.label,
    required this.range,
    required this.selected,
    required this.onPressed,
    required this.focusNode,
  });

  /// Its name ([RawNamedDateRange.label]).
  final String label;

  /// The days a press chooses, cut to those the calendar offers; null where it
  /// offers none of them, or not one of its ends, and the range is disabled.
  final RawDateRange? range;

  /// Whether it is the range chosen now, by a press here or on its days. Where
  /// two have the same days, the one pressed.
  final bool selected;

  /// Chooses it; null while it is disabled.
  final VoidCallback? onPressed;

  /// The focus node its button takes, with which the arrow keys reach it.
  final FocusNode focusNode;
}

/// Builds the button of a range with a name, such as a design system's chip or
/// list row: it takes the details' [RawNamedDateRangeDetails.onPressed] and
/// [RawNamedDateRangeDetails.focusNode], and shows and says whether it is
/// selected.
///
/// {@category Forms & fields}
typedef RawNamedDateRangeBuilder = Widget Function(
  BuildContext context,
  RawNamedDateRangeDetails range,
);

/// Ranges to choose by their names beside or over a [RawCalendarDatePicker]
/// that chooses a range, headless: "Last 7 days", "This month".
///
/// It shares the calendar's [controller]. A press chooses both ends of a range
/// there and turns to them. The one with the days chosen now is marked, also
/// when they were chosen in the calendar. They are one tab stop: the arrow
/// keys, Home and End move between them, Enter or Space chooses. A screen
/// reader hears the name, its days and whether it is chosen. In a row that
/// scrolls the one marked is in sight, and the row runs out through the padding
/// round it, to the edge of the page or the panel it stands on.
///
/// ```dart
/// Row(
///   crossAxisAlignment: CrossAxisAlignment.start,
///   children: [
///     RawNamedDateRanges(
///       controller: calendar,
///       ranges: const [
///         RawNamedDateRange.today('Today'),
///         RawNamedDateRange.thisMonth('This month'),
///       ],
///     ),
///     Expanded(
///       child: RawCalendarDatePicker(
///         controller: calendar,
///         dayBuilder: (context, day, states) => Text(day.label),
///       ),
///     ),
///   ],
/// )
/// ```
///
/// {@category Forms & fields}
class RawNamedDateRanges extends StatefulWidget {
  /// The [ranges] of the calendar with [controller].
  const RawNamedDateRanges({
    super.key,
    required this.controller,
    required this.ranges,
    this.onChanged,
    this.months = 1,
    this.firstWeekday,
    this.dayLabel,
    this.mouseCursor,
    this.rangeBuilder,
    this.direction = Axis.vertical,
    this.spacing = 0,
    this.layoutBuilder,
  });

  /// The calendar's days, today and the range chosen
  /// ([RawCalendarMode.range]). A range is cut to the days it offers.
  final RawCalendarController controller;

  /// The ranges, in order.
  final List<RawNamedDateRange> ranges;

  /// Called with the range pressed, after [controller] took it.
  final ValueChanged<RawDateRange>? onChanged;

  /// How many months the calendar shows at once
  /// ([RawCalendarDatePicker.months]).
  final int months;

  /// The day a week starts on ([DateTime.monday] … [DateTime.sunday]), as in
  /// the calendar; null: [RawWidgetsLocalizations.firstDayOfWeek].
  final int? firstWeekday;

  /// A day's name for a screen reader; null:
  /// [RawWidgetsLocalizations.formatFullDate].
  final String Function(DateTime day)? dayLabel;

  /// The cursor over a range's button; null: [RawButton]'s.
  final MouseCursor? mouseCursor;

  /// Builds one range's button; null shows its name.
  final RawNamedDateRangeBuilder? rangeBuilder;

  /// Whether they stand one under the other, each as wide as the widest, or in
  /// a row that scrolls.
  final Axis direction;

  /// The room between two of them.
  final double spacing;

  /// Lays the ranges out in another way than [direction] and [spacing] do.
  final Widget Function(BuildContext context, List<Widget> ranges)?
  layoutBuilder;

  @override
  State<RawNamedDateRanges> createState() => _RawNamedDateRangesState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(
        IterableProperty<String>('ranges', [
          for (final range in ranges) range.label,
        ]),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(DateTime day)>.has(
          'dayLabel',
          dayLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<RawNamedDateRangeBuilder>.has(
          'rangeBuilder',
          rangeBuilder,
        ),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> ranges)
        >.has('layoutBuilder', layoutBuilder),
      );
  }
}

class _RawNamedDateRangesState extends State<RawNamedDateRanges> {
  final List<FocusNode> _nodes = [];

  // The one last pressed: marked where another has the same days.
  int? _pressed;

  // The place of the one marked; -1 for none, null before the first build.
  int? _marked;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(RawNamedDateRanges oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  void _press(int index, RawDateRange range) {
    _pressed = index;
    widget.controller.selectRange(range, months: widget.months);
    widget.onChanged?.call(range);
  }

  // Shows a range the arrow keys went to, where they scroll.
  static void _reveal(FocusNode node) {
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(node.context!, alignmentPolicy: policy).ignore();
    }
  }

  // Shows the one marked in a row that scrolls: in the middle of it at first,
  // and later no further than it needs. What is round the row stays.
  void _marks(int index) {
    final first = _marked == null;
    if (index == _marked) return;
    _marked = index;
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index >= _nodes.length) return;
      final button = _nodes[index].context;
      final row = button == null ? null : Scrollable.maybeOf(button);
      if (row == null || row == Scrollable.maybeOf(context)) return;
      final box = button!.findRenderObject();
      if (box == null) return;
      if (first) {
        row.position.ensureVisible(box, alignment: .5).ignore();
        return;
      }
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ]) {
        row.position.ensureVisible(box, alignmentPolicy: policy).ignore();
      }
    });
  }

  Widget _layout(BuildContext context, List<Widget> items) {
    if (widget.direction == Axis.vertical) {
      return IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: widget.spacing,
          children: items,
        ),
      );
    }
    // No scrollbar lies over the row, so a mouse drags it too.
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: _RunsOut(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(spacing: widget.spacing, children: items),
        ),
      ),
    );
  }

  Widget _button(BuildContext context, RawNamedDateRangeDetails range) =>
      RawButton(
        focusNode: range.focusNode,
        onPressed: range.onPressed,
        mouseCursor: widget.mouseCursor,
        selected: range.selected,
        semanticSelected: range.selected,
        builder: (context, states, _) => Text(range.label),
      );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final ranges = widget.ranges;
    while (_nodes.length < ranges.length) {
      _nodes.add(FocusNode(debugLabel: 'RawNamedDateRange'));
    }
    final c = widget.controller;
    final firstWeekday = widget.firstWeekday ?? words.firstDayOfWeek;
    final offered = [
      for (final range in ranges)
        c._offered(range.rangeOf(c.currentDate, firstWeekday)),
    ];
    final value = c.selectedRange;
    final pressed = _pressed;
    final marked = value == null
        ? -1
        : pressed != null &&
              pressed < offered.length &&
              offered[pressed] == value
        ? pressed
        : offered.indexOf(value);
    _marks(marked);
    final dayLabel = widget.dayLabel ?? words.formatFullDate;
    Widget item(int i) {
      final range = offered[i];
      final node = _nodes[i];
      final label = ranges[i].label;
      final details = RawNamedDateRangeDetails(
        label: label,
        range: range,
        selected: i == marked,
        onPressed: range == null ? null : () => _press(i, range),
        focusNode: node,
      );
      return RawRovingFocusItem(
        focusNode: node,
        enabled: range != null,
        selected: i == marked,
        order: i,
        onMovedTo: () => _reveal(node),
        // The days join what the button says.
        child: MergeSemantics(
          child: Semantics(
            hint: range == null
                ? null
                : range.start == range.end
                ? dayLabel(range.start)
                : words.chartRangeLabel(
                    dayLabel(range.start),
                    dayLabel(range.end!),
                  ),
            child:
                widget.rangeBuilder?.call(context, details) ??
                _button(context, details),
          ),
        ),
      );
    }

    final items = [for (var i = 0; i < ranges.length; i++) item(i)];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: words.dateRangePickerHelpText,
      child: RawRovingFocusGroup(
        child:
            widget.layoutBuilder?.call(context, items) ??
            _layout(context, items),
      ),
    );
  }
}

// Cuts a row that scrolls where the padding round it ends: it runs out to the
// edge of the screen, the card or the panel it stands on. Without padding it is
// cut a little outside, so that a focus ring round a button there is whole.
class _RunsOut extends SingleChildRenderObjectWidget {
  const _RunsOut({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRunsOut();
}

class _RenderRunsOut extends RenderProxyBox {
  static const double _ring = 5;

  Rect get _cut {
    final (left, right) = _padding();
    // Nothing scrolls out over and under it: a shadow there is whole.
    return Rect.fromLTRB(
      -math.max(left, _ring),
      -size.height,
      size.width + math.max(right, _ring),
      2 * size.height,
    );
  }

  // The nearest padding on each side, where the row reaches up to it, less the
  // lines of a decoration round it: a frame stays whole.
  (double, double) _padding() {
    double? left, right;
    var outer = 0.0;
    RenderObject inner = this;
    for (var box = parent; box != null; inner = box, box = box.parent) {
      if (left != null && right != null) {
        if (box is! RenderBox) continue;
        if ((box.size.width - outer).abs() > 0.5) break;
        if (box case RenderDecoratedBox(
          :final decoration,
          :final configuration,
        )) {
          final lines = decoration.padding.resolve(configuration.textDirection);
          left = math.max(0, left - lines.left);
          right = math.max(0, right - lines.right);
        }
        continue;
      }
      final (padding, width) = switch (box) {
        RenderPadding(:final child?) => (
          box.padding.resolve(box.textDirection),
          child.size.width,
        ),
        RenderSliverPadding(:final child?, :final resolvedPadding?)
            when box.constraints.axis == Axis.vertical =>
          (resolvedPadding, child.constraints.crossAxisExtent),
        _ => (EdgeInsets.zero, 0.0),
      };
      if (padding.horizontal == 0) continue;
      outer = width + padding.horizontal;
      final row = MatrixUtils.transformRect(
        getTransformTo(inner),
        Offset.zero & size,
      );
      if (padding.left > 0) left ??= row.left.abs() < 0.5 ? padding.left : 0;
      if (padding.right > 0) {
        right ??= (row.right - width).abs() < 0.5 ? padding.right : 0;
      }
    }
    return (left ?? 0, right ?? 0);
  }

  @override
  Rect describeApproximatePaintClip(RenderObject child) => _cut;

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      _cut,
      super.paint,
      oldLayer: layer as ClipRectLayer?,
    );
  }
}

/// How a calendar selects.
///
/// {@category Forms & fields}
enum RawCalendarMode {
  /// One day.
  single,

  /// A range: the first press the start, the next the end.
  range,

  /// Any set of days, each press toggling one.
  multiple,
}

/// A calendar's state: the shown month, the keyboard's day and the
/// selection.
///
/// The caller makes it (a State's field, say), keeps it across rebuilds
/// and disposes it; a widget it is given to only listens to it.
///
/// ```dart
/// RawCalendarController(firstDate: DateTime(2026), lastDate: DateTime(2027))
/// ```
///
/// {@category Forms & fields}
class RawCalendarController extends ChangeNotifier {
  /// A calendar between [firstDate] and [lastDate]. It opens on the month of
  /// `initialMonth`, else of the selection (its earliest day), else of
  /// [currentDate].
  RawCalendarController({
    required DateTime firstDate,
    required DateTime lastDate,
    this.mode = RawCalendarMode.single,
    DateTime? initialMonth,
    DateTime? selectedDate,
    RawDateRange? selectedRange,
    Iterable<DateTime> selectedDates = const [],
    this.selectable,
    DateTime? currentDate,
  }) : firstDate = dateOnly(firstDate),
       lastDate = dateOnly(lastDate),
       currentDate = dateOnly(currentDate ?? DateTime.now()),
       _selected = selectedDate == null ? null : dateOnly(selectedDate),
       _range = selectedRange,
       _days = {for (final d in selectedDates) dateOnly(d)} {
    assert(!this.lastDate.isBefore(this.firstDate));
    final start =
        initialMonth ??
        _selected ??
        _range?.start ??
        _earliest(_days) ??
        this.currentDate;
    _focused = _clamp(dateOnly(start));
    _month = _monthOf(_focused);
  }

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// How it selects.
  final RawCalendarMode mode;

  /// Which days can be chosen, beside the bounds; null for all.
  final bool Function(DateTime day)? selectable;

  /// Today, marked in the grid.
  final DateTime currentDate;

  late DateTime _month;
  late DateTime _focused;
  DateTime? _selected;
  RawDateRange? _range;
  final Set<DateTime> _days;
  DateTime? _hovered;

  DateTime _clamp(DateTime d) => d.isBefore(firstDate)
      ? firstDate
      : d.isAfter(lastDate)
      ? lastDate
      : d;

  /// The first shown month (its first day).
  DateTime get month => _month;

  /// The day the keyboard is on.
  DateTime get focusedDay => _focused;

  /// The chosen day ([RawCalendarMode.single]).
  DateTime? get selectedDate => _selected;

  /// The chosen range ([RawCalendarMode.range]).
  RawDateRange? get selectedRange => _range;

  /// The chosen days ([RawCalendarMode.multiple]), in order.
  List<DateTime> get selectedDates => _days.toList()..sort();

  /// The day a pointer rests on (or the keyboard's day) while a range waits
  /// for its end, which [preview] runs to; the picker sets it.
  DateTime? get hovered => _hovered;

  /// Whether [day] is inside the bounds and [selectable].
  bool isSelectable(DateTime day) {
    final d = dateOnly(day);
    if (d.isBefore(firstDate) || d.isAfter(lastDate)) return false;
    return selectable?.call(d) ?? true;
  }

  /// Whether an earlier month can be shown.
  bool get canGoBack => _month.isAfter(_monthOf(firstDate));

  /// Whether a later month can be shown ([months] shown at once).
  bool canGoForward([int months = 1]) =>
      _addMonths(_month, months - 1).isBefore(_monthOf(lastDate));

  // Opens [months] at once on ones with days to choose: none stands after the
  // last day's month while an earlier one could be shown.
  void _open(int months) {
    final latest = _monthOf(_addMonths(_monthOf(lastDate), 1 - months));
    if (!_month.isAfter(latest)) return;
    final earliest = _monthOf(firstDate);
    _month = latest.isBefore(earliest) ? earliest : latest;
  }

  /// Shows the month [delta] months on, the keyboard's day moving with it.
  void turn(int delta) {
    final next = _monthOf(_addMonths(_month, delta));
    if (next.isBefore(_monthOf(firstDate)) ||
        next.isAfter(_monthOf(lastDate))) {
      return;
    }
    _month = next;
    _focused = _clamp(_addMonths(_focused, delta));
    notifyListeners();
  }

  /// Puts the keyboard on [day], turning to its month when it is not shown
  /// ([months] shown at once).
  void focus(DateTime day, {int months = 1}) {
    final d = _clamp(dateOnly(day));
    _focused = d;
    final m = _monthOf(d);
    if (m.isBefore(_month)) {
      _month = m;
    } else if (!m.isBefore(_monthOf(_addMonths(_month, months)))) {
      _month = _monthOf(_addMonths(m, -(months - 1)));
    }
    notifyListeners();
  }

  /// Moves the keyboard's day by [days].
  void moveFocus(int days, {int months = 1}) =>
      focus(_addDays(_focused, days), months: months);

  /// Moves the keyboard's day by [delta] months.
  void moveFocusMonths(int delta, {int months = 1}) =>
      focus(_addMonths(_focused, delta), months: months);

  // The day a pointer rests on, for a range's preview; null when it leaves.
  void _hover(DateTime? day) {
    final d = day == null ? null : dateOnly(day);
    if (_sameDay(d, _hovered) || (d == null && _hovered == null)) return;
    _hovered = d;
    notifyListeners();
  }

  /// Selects [day] as the mode says: the day; the range's start, then its
  /// end (a day before the start starts again there); or a day toggled.
  void select(DateTime day) {
    final d = dateOnly(day);
    if (!isSelectable(d)) return;
    _focused = d;
    switch (mode) {
      case RawCalendarMode.single:
        _selected = d;
      case RawCalendarMode.range:
        final r = _range;
        if (r == null || r.isComplete || d.isBefore(r.start)) {
          _range = RawDateRange(d);
        } else {
          _range = RawDateRange(r.start, d);
          _hovered = null;
        }
      case RawCalendarMode.multiple:
        if (!_days.remove(d)) _days.add(d);
    }
    notifyListeners();
  }

  /// Chooses the whole of [range] ([RawCalendarMode.range]), cut to the days
  /// it offers, and shows its last day, its first too where the [months] shown
  /// at once have room for both. A range with none of its days offered, or an
  /// end that can't be chosen, changes nothing.
  void selectRange(RawDateRange range, {int months = 1}) {
    assert(mode == RawCalendarMode.range, 'This calendar chooses no range.');
    final offered = _offered(range);
    if (offered == null) return;
    _range = offered;
    _hovered = null;
    focus(offered.start, months: months);
    focus(offered.end!, months: months);
  }

  // [range] within the bounds; null where nothing is left of it, or an end
  // can't be chosen.
  RawDateRange? _offered(RawDateRange range) {
    final start = dateOnly(range.start);
    final end = dateOnly(range.end ?? range.start);
    if (end.isBefore(start) ||
        end.isBefore(firstDate) ||
        start.isAfter(lastDate)) {
      return null;
    }
    final offered = RawDateRange(_clamp(start), _clamp(end));
    return isSelectable(offered.start) && isSelectable(offered.end!)
        ? offered
        : null;
  }

  /// Clears the selection.
  void clear() {
    _selected = null;
    _range = null;
    _days.clear();
    notifyListeners();
  }

  /// The range a waiting start and a resting pointer preview, or null.
  RawDateRange? get preview {
    final r = _range;
    final h = _hovered;
    if (mode != RawCalendarMode.range || r == null || r.isComplete) {
      return null;
    }
    if (h == null || h.isBefore(r.start)) return null;
    return RawDateRange(r.start, h);
  }

  /// [day] as the grid paints it, its number written as [label] (see
  /// [RawCalendarDayDetails.label]; null: in ASCII digits).
  RawCalendarDayDetails dayOf(
    DateTime day, {
    required DateTime inMonth,
    String? label,
  }) {
    final d = dateOnly(day);
    final r = _range;
    final p = preview;
    final chosen = switch (mode) {
      RawCalendarMode.single => _sameDay(d, _selected),
      RawCalendarMode.range =>
        r != null && (_sameDay(d, r.start) || _sameDay(d, r.end)),
      RawCalendarMode.multiple => _days.contains(d),
    };
    return RawCalendarDayDetails(
      date: d,
      inMonth: d.month == inMonth.month && d.year == inMonth.year,
      isToday: _sameDay(d, currentDate),
      selected: chosen,
      isRangeStart: r != null && _sameDay(d, r.start),
      isRangeEnd: r != null && _sameDay(d, r.end),
      inRange: r != null && r.isComplete && r.contains(d),
      inPreview: p != null && p.contains(d),
      isPreviewEnd: p != null && _sameDay(d, p.end),
      enabled: isSelectable(d),
      focused: _sameDay(d, _focused),
      label: label,
    );
  }

  /// The weeks of [month] as the grid shows them, each seven days, starting
  /// on [firstWeekday] ([DateTime.monday] … [DateTime.sunday]).
  List<List<DateTime>> weeksOf(DateTime month, int firstWeekday) {
    final first = _monthOf(month);
    final lead = (first.weekday - firstWeekday) % 7;
    var day = _addDays(first, -lead);
    final weeks = <List<DateTime>>[];
    final next = DateTime(first.year, first.month + 1);
    while (day.isBefore(next)) {
      weeks.add([for (var i = 0; i < 7; i++) _addDays(day, i)]);
      day = _addDays(day, 7);
    }
    return weeks;
  }
}

/// One day as the grid paints it.
///
/// {@category Forms & fields}
@immutable
class RawCalendarDayDetails {
  /// A day; the controller makes these.
  const RawCalendarDayDetails({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.selected,
    required this.isRangeStart,
    required this.isRangeEnd,
    required this.inRange,
    required this.inPreview,
    required this.isPreviewEnd,
    required this.enabled,
    required this.focused,
    this._label,
  });

  /// The calendar day it stands for.
  final DateTime date;

  /// Whether it belongs to the month around it (else a neighbour's, shown
  /// to fill the week).
  final bool inMonth;

  /// Whether it is today.
  final bool isToday;

  /// Whether it is chosen (a range's ends count).
  final bool selected;

  /// Whether a range starts on it, a waiting one's too (a start chosen, no
  /// end yet).
  final bool isRangeStart;

  /// Whether a range ends on it.
  final bool isRangeEnd;

  /// Whether a whole range covers it.
  final bool inRange;

  /// Whether the preview of a range waiting for its end covers it: from the
  /// waiting start ([isRangeStart]) to the preview's end ([isPreviewEnd]).
  final bool inPreview;

  /// Whether the preview of a range waiting for its end ends on it: the day
  /// the pointer rests on, or the keyboard's day, when it is on or after
  /// the start. A day builder draws it as it draws a finished range's end
  /// ([isRangeEnd]), with no need to read the controller. On the start
  /// itself, both [isRangeStart] and this are true.
  final bool isPreviewEnd;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether the keyboard is on it (ring it while the grid has focus; the
  /// cell's states carry [WidgetState.focused] then).
  final bool focused;

  /// The day's number as the grid writes it, in the app's digits: what
  /// [RawWidgetsLocalizations.formatDecimal] writes for the day of the month
  /// (English's 20, Arabic's ٢٠), as Material's day picker writes it.
  ///
  /// A [RawCalendarDatePicker.dayBuilder] paints this rather than
  /// `'${date.day}'`, which stays in ASCII digits in every language. A day
  /// made without one reads its number in ASCII digits. A screen reader says
  /// the whole date instead ([RawCalendarDatePicker.dayLabel]).
  String get label => _label ?? '${date.day}';
  final String? _label;
}

/// Paints one day for its [states] ([WidgetState.selected] when chosen,
/// [WidgetState.focused] while the keyboard is on it, hovered, pressed,
/// disabled).
///
/// {@category Forms & fields}
typedef RawCalendarDayBuilder = Widget Function(
  BuildContext context,
  RawCalendarDayDetails day,
  Set<WidgetState> states,
);

/// A month's header, as [RawCalendarDatePicker.headerBuilder] gets it.
///
/// {@category Forms & fields}
@immutable
class RawCalendarHeaderDetails {
  /// A header for [month].
  const RawCalendarHeaderDetails({
    required this.month,
    required this.label,
    required this.previous,
    required this.next,
  });

  /// The month (its first day).
  final DateTime month;

  /// Its name ("March 2026").
  final String label;

  /// Shows the month before; null at the first month (the first shown
  /// month's header only).
  final VoidCallback? previous;

  /// Shows the month after; null at the last (the last shown month's
  /// header only).
  final VoidCallback? next;
}

/// One or more month grids over a [RawCalendarController].
///
/// ```dart
/// RawCalendarDatePicker(
///   controller: controller,
///   dayBuilder: (context, day, states) => Text(day.label),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawCalendarDatePicker extends StatefulWidget {
  /// A calendar over [controller].
  const RawCalendarDatePicker({
    super.key,
    required this.controller,
    required this.dayBuilder,
    this.headerBuilder,
    this.weekdayBuilder,
    this.monthsBuilder,
    this.months = 1,
    this.firstWeekday,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
    this.dayLabel,
    this.monthLabel,
    this.weekdayLabel,
    this.showOutsideDays = true,
    this.minDayWidth = 0,
    this.mouseCursor,
  }) : assert(months > 0),
       assert(
         firstWeekday == null || (firstWeekday >= 1 && firstWeekday <= 7),
         'firstWeekday is DateTime.monday … DateTime.sunday',
       ),
       assert(minDayWidth >= 0);

  /// The model: the shown month, the keyboard's day and the selection.
  /// The caller makes it, keeps it across
  /// rebuilds and disposes it.
  final RawCalendarController controller;

  /// The cursor over a day; a [WidgetStateMouseCursor] resolves per state.
  /// Null: a click cursor over what presses, the one under it over what does not.
  final MouseCursor? mouseCursor;

  /// Paints a day.
  ///
  /// The day stands in a tap target at least as tall as the minimum tap
  /// target (what [RawTapTargets.of] and [RawTapTargets.sizeOn] read: 40 by
  /// 40 for a finger and 24 by 24 for a pointer, unless the design system's
  /// [RawTapTargetScope] sets its own), as wide as its column. A smaller
  /// visible box is centred in it, and a tap anywhere in it picks the day. A
  /// visible box that draws the grid's rules (borders that meet the next
  /// row's) is built at the minimum tap target's height, or the rules gap
  /// between rows.
  final RawCalendarDayBuilder dayBuilder;

  /// Paints a month's header; null shows its label.
  final Widget Function(BuildContext context, RawCalendarHeaderDetails header)?
  headerBuilder;

  /// Paints a weekday's heading ([DateTime.monday] …).
  final Widget Function(BuildContext context, int weekday, String label)?
  weekdayBuilder;

  /// Lays out the months side by side or stacked; null puts them in a row.
  final Widget Function(BuildContext context, List<Widget> months)?
  monthsBuilder;

  /// How many months show at once (two for a range picker on a wide
  /// screen). They open on ones with days to choose: with the last day in
  /// December, two show November and December.
  final int months;

  /// The day a week starts on ([DateTime.monday] … [DateTime.sunday]). Null
  /// takes it from [RawWidgetsLocalizations.firstDayOfWeek], as
  /// `CalendarDatePicker` takes it from its localizations.
  final int? firstWeekday;

  /// Called with the day a press or Enter chose, after [controller] took
  /// it: the controller holds what it made of it (a date, a range's end, a
  /// day added or taken away).
  final ValueChanged<DateTime>? onChanged;

  /// The grid's one focus.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// A day's name for a screen reader; null:
  /// [RawWidgetsLocalizations.formatFullDate].
  final String Function(DateTime day)? dayLabel;

  /// A month's name; null:
  /// [RawWidgetsLocalizations.formatMonthYear].
  final String Function(DateTime month)? monthLabel;

  /// A weekday's short heading; null:
  /// [RawWidgetsLocalizations.formatShortWeekday].
  final String Function(int weekday)? weekdayLabel;

  /// Whether days of the neighbouring months fill the first and last weeks
  /// (they cannot be focused by a screen reader's swipe and read as such).
  final bool showOutsideDays;

  /// A day's least width, its touch target: where seven do not fit the
  /// month's width, each day keeps it and overhangs its seventh, centred
  /// (Compose's `minimumInteractiveComponentSize`). 0, the default, keeps
  /// each day to its seventh.
  final double minDayWidth;

  @override
  State<RawCalendarDatePicker> createState() => _RawCalendarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<RawCalendarController>('controller', controller),
      )
      ..add(
        ObjectFlagProperty<RawCalendarDayBuilder>.has('dayBuilder', dayBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawCalendarHeaderDetails header)
        >.has('headerBuilder', headerBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, int weekday, String label)
        >.has('weekdayBuilder', weekdayBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> months)
        >.has('monthsBuilder', monthsBuilder),
      )
      ..add(IntProperty('months', months, defaultValue: 1))
      ..add(IntProperty('firstWeekday', firstWeekday, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(DateTime day)>.has(
          'dayLabel',
          dayLabel,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(DateTime month)>.has(
          'monthLabel',
          monthLabel,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(int weekday)>.has(
          'weekdayLabel',
          weekdayLabel,
        ),
      )
      ..add(
        FlagProperty(
          'showOutsideDays',
          value: showOutsideDays,
          ifFalse: 'showOutsideDays: false',
          defaultValue: true,
        ),
      )
      ..add(DoubleProperty('minDayWidth', minDayWidth, defaultValue: 0));
  }
}

class _RawCalendarState extends State<RawCalendarDatePicker> {
  String _dayLabel(DateTime day) =>
      (widget.dayLabel ?? RawWidgetsLocalizations.of(context).formatFullDate)(
        day,
      );

  String _monthLabel(DateTime month) =>
      (widget.monthLabel ??
      RawWidgetsLocalizations.of(context).formatMonthYear)(month);

  int get _firstWeekday =>
      widget.firstWeekday ?? RawWidgetsLocalizations.of(context).firstDayOfWeek;

  String _weekdayLabel(int weekday) =>
      (widget.weekdayLabel ??
      RawWidgetsLocalizations.of(context).formatShortWeekday)(weekday);

  FocusNode? _own;
  // Whether the keyboard's day is lit: the calendar's focus, shown as a
  // browser's :focus-visible shows it (a popover a click opened lights no
  // day until a key).
  bool _keyboard = false;
  late final RawFocusShown _focus;

  FocusNode get _node =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'RawCalendarDatePicker'));

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _keyboard = on));
    widget.controller
      .._open(widget.months)
      ..addListener(_changed);
    _node.addListener(_focusMoved);
  }

  @override
  void didUpdateWidget(RawCalendarDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
    if (oldWidget.controller != widget.controller ||
        oldWidget.months != widget.months) {
      widget.controller._open(widget.months);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _own)?.removeListener(_focusMoved);
      _node.addListener(_focusMoved);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    (widget.focusNode ?? _own)?.removeListener(_focusMoved);
    _focus.dispose();
    _own?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  // Whether the days hold the focus themselves, not a part inside (a header's
  // arrow, which a screen reader reads by itself).
  bool _onDays = false;

  void _focusMoved() {
    final onDays = _node.hasPrimaryFocus;
    if (onDays && !_onDays) {
      rawAnnounce(context, _dayLabel(widget.controller.focusedDay));
    }
    _onDays = onDays;
    _changed();
  }

  void _select(DateTime day) {
    widget.controller.select(day);
    widget.onChanged?.call(day);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    // The keys are the grid's while it holds the focus itself: on a part
    // inside it (a header's arrow) they are that part's, and move no day
    // out of sight, as Material's day grid leaves its header's keys alone.
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final c = widget.controller;
    final n = widget.months;
    final key = event.logicalKey;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    final day = c.focusedDay;
    final weekStart = (day.weekday - _firstWeekday) % 7;
    void move(int days) => c.moveFocus(days, months: n);
    if (key == LogicalKeyboardKey.arrowLeft) {
      move(rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      move(rtl ? -1 : 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      move(-7);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      move(7);
    } else if (key == LogicalKeyboardKey.home) {
      move(-weekStart);
    } else if (key == LogicalKeyboardKey.end) {
      move(6 - weekStart);
    } else if (key == LogicalKeyboardKey.pageUp) {
      c.moveFocusMonths(shift ? -12 : -1, months: n);
    } else if (key == LogicalKeyboardKey.pageDown) {
      c.moveFocusMonths(shift ? 12 : 1, months: n);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _select(day);
    } else {
      return KeyEventResult.ignored;
    }
    if (c.mode == RawCalendarMode.range) c._hover(c.focusedDay);
    // The keyboard's day is no node's focus: a screen reader is told it,
    // and what scrolls round the grid shows it.
    if (c.focusedDay != day) {
      rawAnnounce(context, _dayLabel(c.focusedDay));
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
    return KeyEventResult.handled;
  }

  // The keyboard's day as last built, in its own month.
  BuildContext? _focusedCell;

  // Scrolls each scroll view round the grid (a popup's, the page's) the
  // least that shows the keyboard's day whole.
  void _reveal() {
    final cell = _focusedCell;
    if (!mounted || cell == null || !cell.mounted) return;
    cell.findRenderObject()?.showOnScreen();
  }

  Widget _monthGrid(BuildContext context, int index) {
    final c = widget.controller;
    final month = DateTime(c.month.year, c.month.month + index);
    final header = RawCalendarHeaderDetails(
      month: month,
      label: _monthLabel(month),
      previous: index == 0 && c.canGoBack ? () => c.turn(-1) : null,
      next: index == widget.months - 1 && c.canGoForward(widget.months)
          ? () => c.turn(1)
          : null,
    );
    final weekdays = [
      for (var i = 0; i < 7; i++) (_firstWeekday - 1 + i) % 7 + 1,
    ];
    // The keyboard's day is lit while the grid itself holds the focus, not
    // while a part inside it does (a header's arrow, which shows its own):
    // one part reads focused, as in Material's CalendarDatePicker.
    final focusShows = _keyboard && _node.hasPrimaryFocus;
    Widget cell(DateTime date) {
      final day = c.dayOf(
        date,
        inMonth: month,
        label: RawWidgetsLocalizations.of(context).formatDecimal(date.day),
      );
      if (!day.inMonth && !widget.showOutsideDays) {
        return const SizedBox.shrink();
      }
      final lit = day.focused && day.inMonth && focusShows;
      // The day is a tap target at the floor: a face smaller than it stands
      // in a target as tall as the floor and as wide as its column.
      Widget face = RawTapTargetPadding(
        child: RawButton(
          onPressed: day.enabled ? () => _select(date) : null,
          mouseCursor: widget.mouseCursor,
          selected: day.selected,
          semanticLabel: _dayLabel(date),
          semanticSelected: day.selected || day.inRange,
          enableFeedback: false,
          excludeSemantics: true,
          builder: (context, states, _) => widget.dayBuilder(context, day, {
            ...states,
            if (lit) WidgetState.focused,
          }),
        ),
      );
      // Above the target, so a neighbour's day leaves no empty node.
      if (!day.inMonth) face = ExcludeSemantics(child: face);
      if (c.mode == RawCalendarMode.range && day.enabled) {
        face = MouseRegion(onEnter: (_) => c._hover(date), child: face);
      }
      final shown = face;
      // The grid holds the focus and lights the keyboard's day: a day takes
      // none, and does not tell assistive technology it could.
      return RawNoFocusSemantics(
        child: ExcludeFocus(
          child: Builder(
            builder: (context) {
              if (day.focused && day.inMonth) _focusedCell = context;
              return shown;
            },
          ),
        ),
      );
    }

    final weeks = c.weeksOf(month, _firstWeekday);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Before the days, though the grid's focus spans the header too.
        FocusTraversalOrder(
          order: const NumericFocusOrder(0),
          child: Semantics(
            // The name joins the grid's node, which takes the focus: a web
            // page would make that one node its banner, so there the month
            // only names the grid.
            header: RawBrowserMenu.inBrowser ? null : true,
            liveRegion: true,
            child:
                widget.headerBuilder?.call(context, header) ??
                Text(header.label),
          ),
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child:
                      widget.weekdayBuilder?.call(
                        context,
                        w,
                        _weekdayLabel(w),
                      ) ??
                      Center(child: Text(_weekdayLabel(w))),
                ),
            ],
          ),
        ),
        for (final week in weeks)
          Row(
            children: [
              for (final d in week)
                Expanded(
                  child: widget.minDayWidth > 0
                      ? _AtLeastWide(width: widget.minDayWidth, child: cell(d))
                      : cell(d),
                ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    _focusedCell = null;
    final months = [
      for (var i = 0; i < widget.months; i++) _monthGrid(context, i),
    ];
    final body =
        widget.monthsBuilder?.call(context, months) ??
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final m in months) Expanded(child: m)],
        );
    // Tab reaches a month's arrows, then the days, as in Material's date
    // picker: by reading order alone the grid, whose focus spans the
    // headers, would come first.
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(1),
        child: FocusHeldFor(
          node: _node,
          part: () {
            final cell = _focusedCell;
            return cell != null && cell.mounted
                ? cell.findRenderObject()
                : null;
          },
          child: Focus(
            focusNode: _node,
            autofocus: widget.autofocus,
            onKeyEvent: _key,
            onFocusChange: _focus.onFocusChange,
            child: MouseRegion(
              onExit: (_) => widget.controller._hover(null),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}

/// [child] at least [width] wide, centred on the width it is given: a day
/// that overhangs its seventh where seven do not fit.
class _AtLeastWide extends SingleChildRenderObjectWidget {
  const _AtLeastWide({required this.width, required super.child});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastWide(width);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAtLeastWide renderObject,
  ) => renderObject.width = width;
}

class _RenderAtLeastWide extends RenderShiftedBox {
  _RenderAtLeastWide(this._width) : super(null);

  double _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints c) =>
      c.maxWidth >= _width ? c : c.copyWith(minWidth: _width, maxWidth: _width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }
}
