import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'calendar.dart';
import 'common.dart';
import 'field.dart';
import 'opening.dart';

/// A time of day: an hour, a minute and a second.
///
/// {@category Inputs}
typedef SpectrumTimeOfDay = RawTimeOfDay;

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

/// A field a date is typed in: a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on. With a calendar at its end it is a [SpectrumDatePicker].
///
/// ```dart
/// SpectrumDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDateField extends StatelessWidget {
  /// A field for the day [value].
  const SpectrumDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
  });

  /// The day; null while the field is not filled.
  final DateTime? value;

  /// Called with the day once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// figures and the corner.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).textFieldStyle];
    final enabled = onChanged != null;
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: SpectrumFieldShell(
        layers: layers,
        size: own,
        enabled: enabled,
        isError: errorText != null,
        child: _days(
          _Look(layers, own, enabled),
          value: value,
          onChanged: onChanged,
          firstDate: firstDate,
          lastDate: lastDate,
          semanticLabel: semanticLabel ?? labelText,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field a time is typed in: the hours, the minutes and, with [showSeconds],
/// the seconds.
///
/// ```dart
/// SpectrumTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTimeField extends StatelessWidget {
  /// A field for the time [value].
  const SpectrumTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
  });

  /// The time; null while the field is not filled.
  final SpectrumTimeOfDay? value;

  /// Called with the time once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<SpectrumTimeOfDay?>? onChanged;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether the hours go to 24; as the device has it when null.
  final bool? alwaysUse24HourFormat;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// figures and the corner.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).textFieldStyle];
    final enabled = onChanged != null;
    final look = _Look(layers, own, enabled);
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: SpectrumFieldShell(
        layers: layers,
        size: own,
        enabled: enabled,
        isError: errorText != null,
        child: RawTimeField(
          value: value,
          onChanged: onChanged,
          showSeconds: showSeconds,
          alwaysUse24HourFormat:
              alwaysUse24HourFormat ??
              MediaQuery.alwaysUse24HourFormatOf(context),
          semanticLabel: semanticLabel ?? labelText,
          frameBuilder: _line,
          literalBuilder: look.literal,
          segmentBuilder: look.segment,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumTimeOfDay?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        FlagProperty('showSeconds', value: showSeconds, ifTrue: 'showSeconds'),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for a day, typed or chosen from the calendar its key opens; with
/// [showTime] for a day and a time.
///
/// ```dart
/// SpectrumDatePicker(
///   labelText: 'Due',
///   value: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => due = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDatePicker extends StatelessWidget {
  /// A field for the day [value], between [firstDate] and [lastDate].
  const SpectrumDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.showTime = false,
    this.alwaysUse24HourFormat,
    this.currentDate,
    this.selectableDayPredicate,
    this.months = 1,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The day; null while the field is not filled.
  final DateTime? value;

  /// Called with the day, or null when a part of it is taken away; null turns
  /// the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Whether a time belongs to the day; it stands under the calendar.
  final bool showTime;

  /// Whether the hours go to 24; as the device has it when null.
  final bool? alwaysUse24HourFormat;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// How many months stand side by side.
  final int months;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// figures and the corner.
  final SpectrumStyle? style;

  /// The calendar's look over [SpectrumThemeData.calendarStyle].
  final SpectrumStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final change = onChanged;
    final when = value;
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    DateTime at(DateTime day, SpectrumTimeOfDay time) => DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
      time.second,
    );
    final look = _Look(
      [style, SpectrumTheme.of(context).textFieldStyle],
      own,
      change != null,
    );
    void take(DateTime? day) => change?.call(
      day == null || !showTime || when == null
          ? day
          : at(day, SpectrumTimeOfDay.fromDateTime(when)),
    );
    final name = semanticLabel ?? labelText;
    Widget time() => RawTimeField(
      value: when == null ? null : SpectrumTimeOfDay.fromDateTime(when),
      onChanged: change == null
          ? null
          : (next) {
              if (next != null) {
                change(at(when ?? currentDate ?? DateTime.now(), next));
              }
            },
      alwaysUse24HourFormat: long,
      semanticLabel: RawWidgetsLocalizations.of(context)
          .timePickerInputHelpText,
      frameBuilder: _line,
      literalBuilder: look.literal,
      segmentBuilder: look.segment,
    );
    final days = _days(
      look,
      value: when,
      onChanged: change == null ? null : take,
      firstDate: firstDate,
      lastDate: lastDate,
      semanticLabel: name,
    );
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      child: _Opens(
        look: look,
        isError: errorText != null,
        calendar: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            SpectrumCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: when,
              currentDate: currentDate,
              selectableDayPredicate: selectableDayPredicate,
              months: months,
              autofocus: true,
              style: calendarStyle,
              onDateChanged: change == null
                  ? null
                  : (day) {
                      if (!showTime) close();
                      take(day);
                    },
            ),
            if (showTime)
              ConstrainedBox(
                // As wide as the days over it, however wide the window.
                constraints: BoxConstraints(
                  maxWidth: SpectrumMonths.widthOf(context, months: months),
                ),
                child: SpectrumTimeField(
                  labelText: RawWidgetsLocalizations.of(context)
                      .timePickerInputHelpText,
                  value: when == null
                      ? null
                      : SpectrumTimeOfDay.fromDateTime(when),
                  alwaysUse24HourFormat: long,
                  onChanged: change == null
                      ? null
                      : (next) {
                          if (next != null) {
                            change(
                              at(when ?? currentDate ?? DateTime.now(), next),
                            );
                          }
                        },
                ),
              ),
          ],
        ),
        child: showTime
            ? RawWrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [days, time()],
              )
            : days,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime?>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('showTime', value: showTime, ifTrue: 'showTime'))
      ..add(IntProperty('months', months, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field for the days from one to another, typed or chosen from the calendar
/// its key opens.
///
/// ```dart
/// SpectrumDateRangePicker(
///   labelText: 'Leave',
///   value: leave,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => leave = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumDateRangePicker extends StatefulWidget {
  /// A field for the span [value], between [firstDate] and [lastDate].
  const SpectrumDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.namedRanges = const [],
    this.months = 1,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.size,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The span; null while there is none.
  final SpectrumDateRange? value;

  /// Called with the span once both its ends are there; null turns the field
  /// off.
  final ValueChanged<SpectrumDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// The day marked as today; null takes the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Ranges to choose by their names, such as "Last 7 days", beside the
  /// calendar or in a row over it, the one with the days chosen marked. None
  /// by default.
  final List<RawNamedDateRange> namedRanges;

  /// How many months stand side by side.
  final int months;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// figures and the corner.
  final SpectrumStyle? style;

  /// The calendar's look over [SpectrumThemeData.calendarStyle].
  final SpectrumStyle? calendarStyle;

  @override
  State<SpectrumDateRangePicker> createState() =>
      _SpectrumDateRangePickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumDateRange>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(IntProperty('months', months, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumDateRangePickerState extends State<SpectrumDateRangePicker> {
  // What is typed: a span counts once both its ends are there, in order.
  late DateTime? _start = widget.value?.start, _end = widget.value?.end;

  @override
  void didUpdateWidget(SpectrumDateRangePicker old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      _start = widget.value?.start;
      _end = widget.value?.end;
    }
  }

  void _typed({DateTime? start, DateTime? end}) {
    setState(() {
      _start = start;
      _end = end;
    });
    if (start == null || end == null || end.isBefore(start)) return;
    widget.onChanged?.call(SpectrumDateRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, widget.size);
    final change = widget.onChanged;
    final words = RawWidgetsLocalizations.of(context);
    final look = _Look(
      [widget.style, SpectrumTheme.of(context).textFieldStyle],
      own,
      change != null,
    );
    return spectrumField(
      size: own,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: change != null,
      mergeSemantics: false,
      child: _Opens(
        look: look,
        isError: widget.errorText != null,
        calendar: (context, close) => SpectrumCalendar.range(
          namedRanges: widget.namedRanges,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          selectedRange: widget.value,
          currentDate: widget.currentDate,
          selectableDayPredicate: widget.selectableDayPredicate,
          months: widget.months,
          autofocus: true,
          style: widget.calendarStyle,
          onRangeChanged: change == null
              ? null
              : (next) {
                  close();
                  change(next);
                },
        ),
        // Both days on one line, or under one another where that is too long.
        child: RawWrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _days(
              look,
              value: _start,
              onChanged: change == null
                  ? null
                  : (day) => _typed(start: day, end: _end),
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              semanticLabel: words.dateRangeStartLabel,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: ExcludeSemantics(child: look.literal(context, '–')),
            ),
            _days(
              look,
              value: _end,
              onChanged: change == null
                  ? null
                  : (day) => _typed(start: _start, end: day),
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              semanticLabel: words.dateRangeEndLabel,
            ),
          ],
        ),
      ),
    );
  }
}

// The parts of a date or a time on one line.
Widget _line(BuildContext context, Set<WidgetState> states, Widget segments) =>
    segments;

Widget _days(
  _Look look, {
  required DateTime? value,
  required ValueChanged<DateTime?>? onChanged,
  required DateTime? firstDate,
  required DateTime? lastDate,
  required String? semanticLabel,
}) => RawDateField(
  value: value,
  onChanged: onChanged,
  firstDate: firstDate,
  lastDate: lastDate,
  semanticLabel: semanticLabel,
  frameBuilder: _line,
  literalBuilder: look.literal,
  segmentBuilder: look.segment,
);

// How the parts of a date or a time look in a field.
class _Look {
  const _Look(this.layers, this.size, this.enabled);

  final List<SpectrumStyle?> layers;
  final SpectrumSize size;
  final bool enabled;

  SpectrumPart _part(BuildContext context) => SpectrumPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  }, size: size);

  Widget literal(BuildContext context, String words) {
    final part = _part(context);
    return Text(words, style: part.text(part.words, part.ink(part.inkOwn)));
  }

  // One part: the day, the hour. The one the keys go to is blue.
  Widget segment(BuildContext context, RawDateSegmentDetails segment) {
    final part = _part(context);
    final here = segment.states.contains(WidgetState.focused);
    return SizedBox(
      // As high as the field to press.
      height: math.max(part.heightOf(context) - 4, 0),
      child: Center(
        widthFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: here ? part.colors.palette[SpectrumHue.blue][800] : null,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Text(
              segment.text,
              style: part.text(
                part.words,
                here ? const Color(0xFFFFFFFF) : part.ink(part.inkOwn),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A field with the entries [child], whose key opens [calendar] under it.
class _Opens extends StatelessWidget {
  const _Opens({
    required this.look,
    required this.isError,
    required this.calendar,
    required this.child,
  });

  final _Look look;
  final bool isError;
  final Widget Function(BuildContext context, VoidCallback close) calendar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = look._part(context);
    return RawPopover(
      motion: spectrumOpeningMotion,
      semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
      placement: const RawPopoverPlacement(
        gap: 8,
        margin: 12,
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
        maxWidth: 720,
        fit: RawPopoverFit.whole,
      ),
      anchorBuilder: (context, anchor) => SpectrumFieldShell(
        layers: look.layers,
        size: look.size,
        enabled: look.enabled,
        isError: isError,
        padding: EdgeInsetsDirectional.only(
          start: part.edge,
          end: spectrumFieldKeysEnd(part),
        ),
        trailing: RawButton(
          onPressed: look.enabled ? anchor.toggle : null,
          expanded: anchor.isOpen,
          semanticLabel: RawWidgetsLocalizations.of(context).datePickerHelpText,
          mouseCursor: SpectrumPart.cursor(look.layers, enabled: look.enabled),
          builder: (context, states, _) => SpectrumFieldKey(
            sign: const SpectrumIcon(SpectrumIcons.calendar),
            states: {...states, if (anchor.isOpen) WidgetState.hovered},
            size: look.size,
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: child,
        ),
      ),
      overlayBuilder: (context, info) => ConstrainedBox(
        constraints: BoxConstraints.loose(
          Size(_widest(info), info.maxSize.height),
        ),
        child: SpectrumFloating(
          info: info,
          layers: [SpectrumTheme.of(context).popoverStyle],
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: SingleChildScrollView(child: calendar(context, info.close)),
        ),
      ),
    );
  }
}
