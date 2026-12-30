/// A picker for a time of day.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import 'date_picker.dart';

/// A form row for a time of day, such as a reminder: a [MinimalDatePicker] for
/// a time only.
///
/// The value is a [DateTime]; a change keeps its date and sets the hour and the
/// minute.
///
/// ```dart
/// MinimalTimePicker(labelText: 'Remind me at', value: remindAt, onChanged: (v) => setState(() => remindAt = v))
/// ```
class MinimalTimePicker extends StatelessWidget {
  /// A picker labelled [labelText], at [value].
  const MinimalTimePicker({
    super.key,
    required this.labelText,
    required this.value,
    this.onChanged,
    this.wheel = false,
    this.use24HourFormat = true,
    this.confirmSelection = false,
    this.icon,
    this.style,
    this.errorText,
    this.invalid = false,
  });

  /// The label. With [wheel] it isn't shown.
  final String labelText;

  /// The time, on any date.
  final DateTime value;

  /// Called with the new time, on the date of [value]; null disables it.
  final ValueChanged<DateTime>? onChanged;

  /// Whether the columns with hours and minutes stand in the page, instead of a
  /// row that opens them.
  final bool wheel;

  /// Whether it shows 24 hours instead of AM and PM.
  final bool use24HourFormat;

  /// Whether the choice has to be confirmed with Done. On a phone it always
  /// has.
  final bool confirmSelection;

  /// An icon before the label.
  final Widget? icon;

  /// Its style, over [MinimalComponentThemes.datePicker], as
  /// [MinimalDatePicker.style].
  final MinimalStyle? style;

  /// The error text under it. In a `MinimalFormField`, give it to the field
  /// instead.
  final String? errorText;

  /// Whether the time is wrong: the border is red, without an error text.
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MinimalDatePicker(
      labelText: labelText,
      value: value,
      mode: MinimalDatePickerMode.time,
      presentation: wheel
          ? MinimalDatePickerPresentation.wheel
          : MinimalDatePickerPresentation.compact,
      use24HourFormat: use24HourFormat,
      confirmSelection: confirmSelection,
      icon: icon,
      style: style,
      errorText: errorText,
      invalid: invalid,
      onChanged: change == null
          ? null
          : (d) => change(
              DateTime(value.year, value.month, value.day, d.hour, d.minute),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<DateTime>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('wheel', value: wheel, ifTrue: 'wheel'))
      ..add(
        FlagProperty(
          'use24HourFormat',
          value: use24HourFormat,
          ifFalse: 'use24HourFormat: false',
        ),
      )
      ..add(
        FlagProperty(
          'confirmSelection',
          value: confirmSelection,
          ifTrue: 'confirmSelection',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
