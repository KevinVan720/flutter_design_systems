import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'button.dart';
import 'calendar.dart' show WeSpread;
import 'foot.dart';
import 'pickers.dart';

/// Wheels for the hours, the minutes and AM and PM, in the reader's own order,
/// with a button that takes the time. Not exported.
class WeTimeWheels extends StatefulWidget {
  /// Wheels turned to [initialValue].
  const WeTimeWheels({
    super.key,
    required this.initialValue,
    required this.showSeconds,
    required this.alwaysUse24HourFormat,
    required this.onCommit,
    required this.onCancel,
    this.style,
  });

  /// The time they start at; the device's when null.
  final RawTimeOfDay? initialValue;

  /// Whether there is a wheel for the seconds.
  final bool showSeconds;

  /// Whether the hours go to 24.
  final bool alwaysUse24HourFormat;

  /// Called with the time that is taken.
  final ValueChanged<RawTimeOfDay> onCommit;

  /// Called when the time stays as it was.
  final VoidCallback onCancel;

  /// The buttons' look.
  final WeStyle? style;

  @override
  State<WeTimeWheels> createState() => _WeTimeWheelsState();
}

class _WeTimeWheelsState extends State<WeTimeWheels> {
  late RawTimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _time =
        widget.initialValue ?? RawTimeOfDay(hour: now.hour, minute: now.minute);
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final long = widget.alwaysUse24HourFormat;
    // Without the words that stand in quotes in some languages.
    final pattern = words
        .timeFieldPattern(alwaysUse24HourFormat: long)
        .replaceAll(RegExp("'[^']*'"), '');
    final periodAt = pattern.indexOf(RegExp('[abB]'));
    final halves = periodAt >= 0;
    // A time reads from the hours on in every direction; the words before or
    // after it change places.
    final periodFirst =
        (periodAt == 0) == (Directionality.of(context) == TextDirection.ltr);
    final wheels = <(WeWheelColumn, int, RawTimeOfDay Function(int row))>[
      (
        WeWheelColumn(
          semanticLabel: words.timePickerHourLabel,
          itemCount: halves ? 12 : 24,
          looping: true,
          itemLabel: (row) => words.formatHour(
            RawTimeOfDay(hour: row, minute: 0),
            alwaysUse24HourFormat: long,
          ),
        ),
        halves ? _time.hour % 12 : _time.hour,
        (row) => _time.replacing(hour: halves && _time.isPm ? row + 12 : row),
      ),
      (
        WeWheelColumn(
          semanticLabel: words.timePickerMinuteLabel,
          itemCount: 60,
          looping: true,
          itemLabel: (row) =>
              words.formatMinute(RawTimeOfDay(hour: 0, minute: row)),
        ),
        _time.minute,
        (row) => _time.replacing(minute: row),
      ),
      if (widget.showSeconds)
        (
          WeWheelColumn(
            semanticLabel: words.timeFieldSecondLabel,
            itemCount: 60,
            looping: true,
            itemLabel: (row) =>
                words.formatMinute(RawTimeOfDay(hour: 0, minute: row)),
          ),
          _time.second,
          (row) => _time.replacing(second: row),
        ),
    ];
    if (halves) {
      wheels.insert(periodFirst ? 0 : wheels.length, (
        WeWheelColumn(
          semanticLabel: words.timeFieldDayPeriodLabel,
          itemCount: 2,
          itemLabel: (row) => row == 0
              ? words.anteMeridiemAbbreviation
              : words.postMeridiemAbbreviation,
        ),
        _time.isPm ? 1 : 0,
        (row) => _time.replacing(hour: _time.hour % 12 + row * 12),
      ));
    }
    final size = MediaQuery.textScalerOf(context).scale(17) / 17;
    return SizedBox(
      // Room for the two buttons beside each other.
      width: WeSpread.of(context)
          ? null
          : math.max(
              304,
              76.0 * wheels.length * math.max(1, math.min(size, 1.5)),
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: WeWheelPicker(
              semanticLabel: words.timePickerDialHelpText,
              // A window that lies on its side has no room for more.
              visibleItemCount: MediaQuery.sizeOf(context).height < 480 ? 3 : 5,
              autofocus: true,
              columns: [for (final (column, _, _) in wheels) column],
              selection: [for (final (_, row, _) in wheels) row],
              onChanged: (next) => setState(() {
                for (final (index, (_, row, turned)) in wheels.indexed) {
                  if (next[index] != row) _time = turned(next[index]);
                }
              }),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            // The grey band the time stands on begins and ends there.
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: weFootAcross(
              WeButton(
                onPressed: widget.onCancel,
                style: widget.style,
                expand: true,
                child: Text(words.cancelButtonLabel),
              ),
              WeButton.primary(
                onPressed: () => widget.onCommit(_time),
                style: widget.style,
                expand: true,
                child: Text(words.okButtonLabel),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
