import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'button.dart';
import 'pickers.dart';

/// Wheels for the hours, the minutes and AM and PM, in the reader's own order,
/// with a button that takes the time. Not exported.
class BacklitTimeWheels extends StatefulWidget {
  /// Wheels turned to [initialValue].
  const BacklitTimeWheels({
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
  final BacklitStyle? style;

  @override
  State<BacklitTimeWheels> createState() => _BacklitTimeWheelsState();
}

class _BacklitTimeWheelsState extends State<BacklitTimeWheels> {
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
    final wheels = <(BacklitWheelColumn, int, RawTimeOfDay Function(int row))>[
      (
        BacklitWheelColumn(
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
        BacklitWheelColumn(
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
          BacklitWheelColumn(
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
        BacklitWheelColumn(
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
    final size = MediaQuery.textScalerOf(context).scale(15) / 15;
    return SizedBox(
      // Two wheels are narrower than the buttons under them.
      width:
          math.max(76.0 * wheels.length, 212) *
          math.max(1, math.min(size, 1.5)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: BacklitWheelPicker(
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
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 14,
            runSpacing: 14,
            children: [
              BacklitButton.text(
                onPressed: widget.onCancel,
                style: widget.style,
                child: Text(words.cancelButtonLabel),
              ),
              BacklitButton.primary(
                onPressed: () => widget.onCommit(_time),
                style: widget.style,
                child: Text(words.okButtonLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
