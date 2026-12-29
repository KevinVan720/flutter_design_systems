import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'date_field.dart';
import 'field.dart';
import 'named_ranges.dart';
import 'select.dart';

// Two days as one span: a year they share is written once, and this year's
// not at all.
String _spanWords(
  RawWidgetsLocalizations words,
  AuroraDateRange span,
  DateTime today,
) {
  final shared = span.start.year == span.end.year;
  final from = shared
      ? words.formatShortMonthDay(span.start)
      : words.formatMediumDate(span.start);
  final to = shared && span.end.year == today.year
      ? words.formatShortMonthDay(span.end)
      : words.formatMediumDate(span.end);
  return '$from – $to';
}

Widget _field(
  BuildContext context, {
  required AuroraStyle? style,
  required bool isOpen,
  required VoidCallback open,
  required bool enabled,
  required bool wrong,
  required String? shown,
  required String? spoken,
  required String? hintText,
  required FocusNode? focusNode,
}) {
  final layers = [style, AuroraTheme.of(context).selectStyle];
  return RawButton(
    focusNode: focusNode,
    onPressed: enabled ? open : null,
    expanded: isOpen,
    semanticValue: spoken,
    isError: wrong,
    excludeSemantics: shown != null,
    builder: (context, states, _) => auroraChoiceField(
      context,
      layers,
      states,
      shown: shown,
      hintText: hintText,
      icon: AuroraIcons.calendar,
    ),
  );
}

/// A field that opens a calendar for one day.
///
/// To type a date take an [AuroraDateField].
///
/// ```dart
/// AuroraDatePicker(
///   labelText: 'Due',
///   value: due,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   onChanged: (next) => setState(() => due = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraDatePicker extends StatelessWidget {
  /// A field for the day [value].
  const AuroraDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The day; null while there is none.
  final DateTime? value;

  /// Called with the day chosen, or null when it is cleared; null turns the
  /// field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Its name, over it.
  final String? labelText;

  /// Words in the empty field.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The day marked as today; the device's when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the calendar has a button that takes the day away.
  final bool clearable;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its look over [AuroraThemeData.selectStyle].
  final AuroraStyle? style;

  /// The calendar's look over [AuroraThemeData.calendarStyle].
  final AuroraStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final day = value;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      child: AuroraChooser(
        title: labelText ?? words.datePickerHelpText,
        fieldBuilder: (context, {required isOpen, required open}) => _field(
          context,
          style: style,
          isOpen: isOpen,
          open: open,
          enabled: change != null,
          wrong: errorText != null,
          shown: day == null ? null : words.formatMediumDate(day),
          spoken: day == null ? null : words.formatFullDate(day),
          hintText: hintText,
          focusNode: focusNode,
        ),
        builder: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AuroraCalendar(
              firstDate: firstDate,
              lastDate: lastDate,
              selectedDate: day,
              currentDate: currentDate,
              selectableDayPredicate: selectableDayPredicate,
              autofocus: true,
              style: calendarStyle,
              onDateChanged: (next) {
                close();
                change?.call(next);
              },
            ),
            if (clearable && day != null) ...[
              const SizedBox(height: 6),
              AuroraButton.text(
                onPressed: () {
                  close();
                  change?.call(null);
                },
                child: Text(words.clearButtonTooltip),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field that opens a calendar for a span of days.
///
/// {@category Inputs}
class AuroraDateRangePicker extends StatelessWidget {
  /// A field for the days of [value].
  const AuroraDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.namedRanges = const [],
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The days; null while there are none.
  final AuroraDateRange? value;

  /// Called with the days once both ends are chosen; null turns the field off.
  final ValueChanged<AuroraDateRange>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Its name, over it.
  final String? labelText;

  /// Words in the empty field.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The day marked as today; the device's when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Ranges to choose by their names, such as "Last 7 days", beside the
  /// calendar or in a row over it, the one with the days chosen marked. None
  /// by default.
  final List<RawNamedDateRange> namedRanges;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its look over [AuroraThemeData.selectStyle].
  final AuroraStyle? style;

  /// The calendar's look over [AuroraThemeData.calendarStyle].
  final AuroraStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final change = onChanged;
    final span = value;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      child: AuroraChooser(
        title: labelText ?? words.datePickerHelpText,
        fieldBuilder: (context, {required isOpen, required open}) => _field(
          context,
          style: style,
          isOpen: isOpen,
          open: open,
          enabled: change != null,
          wrong: errorText != null,
          shown: span == null
              ? null
              : _spanWords(words, span, currentDate ?? DateTime.now()),
          spoken: span == null
              ? null
              : '${words.dateRangeStartLabel} '
                    '${words.formatFullDate(span.start)}'
                    '${words.listSeparator}${words.dateRangeEndLabel} '
                    '${words.formatFullDate(span.end)}',
          hintText: hintText,
          focusNode: focusNode,
        ),
        builder: (context, close) => AuroraCalendar.range(
          firstDate: firstDate,
          lastDate: lastDate,
          selectedRange: span,
          currentDate: currentDate,
          selectableDayPredicate: selectableDayPredicate,
          namedRanges: namedRanges,
          // Two months side by side where the window has room.
          months:
              MediaQuery.sizeOf(context).width >=
                  14 * AuroraMonths.dayOf(context) +
                      80 +
                      (namedRanges.isEmpty ? 0 : AuroraNamedRanges.room)
              ? 2
              : 1,
          autofocus: true,
          style: calendarStyle,
          onRangeChanged: (next) {
            close();
            change?.call(next);
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraDateRange>('value', value))
      ..add(
        IterableProperty<String>('namedRanges', [
          for (final range in namedRanges) range.label,
        ], ifEmpty: null),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field that opens a calendar with a time under it.
///
/// {@category Inputs}
class AuroraDateTimePicker extends StatelessWidget {
  /// A field for the day and the time of [value].
  const AuroraDateTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.currentDate,
    this.selectableDayPredicate,
    this.alwaysUse24HourFormat,
    this.clearable = false,
    this.focusNode,
    this.style,
    this.calendarStyle,
  });

  /// The day and the time; null while there is none.
  final DateTime? value;

  /// Called with both when they are taken, or null when they are cleared; null
  /// turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day that can be chosen.
  final DateTime firstDate;

  /// The last day that can be chosen.
  final DateTime lastDate;

  /// Its name, over it.
  final String? labelText;

  /// Words in the empty field.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The day marked as today; the device's when null.
  final DateTime? currentDate;

  /// Whether a day can be chosen; all can when null.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether the hours go to 24; as the device has it when null.
  final bool? alwaysUse24HourFormat;

  /// Whether the calendar has a button that takes the day and the time away.
  final bool clearable;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its look over [AuroraThemeData.selectStyle].
  final AuroraStyle? style;

  /// The calendar's look over [AuroraThemeData.calendarStyle].
  final AuroraStyle? calendarStyle;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = AuroraTheme.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final change = onChanged;
    final when = value;
    String time(DateTime at) => words.formatTimeOfDay(
      RawTimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: long,
    );
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      focusNode: focusNode,
      child: AuroraChooser(
        title: labelText ?? words.datePickerHelpText,
        fieldBuilder: (context, {required isOpen, required open}) => _field(
          context,
          style: style,
          isOpen: isOpen,
          open: open,
          enabled: change != null,
          wrong: errorText != null,
          shown: when == null
              ? null
              : '${words.formatMediumDate(when)}, ${time(when)}',
          spoken: when == null
              ? null
              : '${words.formatFullDate(when)}, ${time(when)}',
          hintText: hintText,
          focusNode: focusNode,
        ),
        builder: (context, close) => RawDateTimePicker(
          initialValue: when,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          selectable: selectableDayPredicate,
          onCommit: (next) {
            close();
            change?.call(next);
          },
          onCancel: close,
          builder: (context, picker) => SizedBox(
            // As wide as the month over the time and the buttons.
            width: 7 * AuroraMonths.dayOf(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuroraMonths(
                  controller: picker.calendar,
                  autofocus: true,
                  style: calendarStyle,
                ),
                const SizedBox(height: 12),
                RawTimeField(
                  value: picker.time,
                  onChanged: picker.onTimeChanged,
                  onEditingComplete: picker.commit,
                  alwaysUse24HourFormat: long,
                  semanticLabel: words.timePickerInputHelpText,
                  frameBuilder: (context, states, segments) =>
                      auroraSegmentWell(
                        context,
                        [theme.textFieldStyle],
                        segments,
                        first: auroraFirstOfTime(
                          context,
                          words,
                          picker.time,
                          long: long,
                        ),
                      ),
                  literalBuilder: (context, literal) => auroraDateLiteral(
                    context,
                    [theme.textFieldStyle],
                    literal,
                  ),
                  segmentBuilder: (context, segment) => auroraDateSegment(
                    context,
                    [theme.textFieldStyle],
                    segment,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (clearable && when != null)
                      AuroraButton.text(
                        onPressed: () {
                          close();
                          change?.call(null);
                        },
                        child: Text(words.clearButtonTooltip),
                      ),
                    AuroraButton.text(
                      onPressed: picker.cancel,
                      child: Text(words.cancelButtonLabel),
                    ),
                    AuroraButton.primary(
                      onPressed: picker.commit,
                      child: Text(words.okButtonLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
