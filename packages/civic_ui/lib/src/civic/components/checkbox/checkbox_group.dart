import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../fieldset/fieldset.dart';
import 'checkbox.dart';

/// A question with a checkbox for each of the [options].
///
/// Set [value] and [onChanged] to keep the checked options yourself; without
/// [value] the group keeps them, from [initialValue].
///
/// ```dart
/// CivicCheckboxGroup<String>(
///   labelText: 'How would you like to be contacted?',
///   helperText: 'Select all that apply.',
///   options: const ['Email', 'Phone', 'Text message'],
///   labelOf: (option) => option,
///   value: contact,
///   onChanged: (next) => setState(() => contact = next),
/// )
/// ```
class CivicCheckboxGroup<T> extends StatelessWidget {
  /// A group with [options].
  const CivicCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.helperOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isPageHeading = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The help text of an option; null for none.
  final String? Function(T value)? helperOf;

  /// The checked options; when null, the group keeps them itself.
  final Set<T>? value;

  /// The options that are checked at first, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be changed; all can when null. The checkbox of
  /// [selectAllLabel] doesn't change the others.
  final bool Function(T value)? isEnabled;

  /// The question.
  final String? labelText;

  /// The help text under the question.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the question is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// The label of a checkbox above the options that checks all of them; null
  /// shows none.
  final String? selectAllLabel;

  /// Whether the options are one below the other or side by side.
  final Axis direction;

  /// Its style; see [CivicFieldset.style].
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawCheckboxGroup<T>(
    options: options,
    value: value,
    initialValue: initialValue,
    onChanged: onChanged,
    isEnabled: isEnabled,
    builder: (context, group) => CivicFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      isPageHeading: isPageHeading,
      direction: direction,
      style: style,
      children: [
        if (selectAllLabel case final all?)
          CivicCheckbox(
            value: group.allChecked,
            tristate: true,
            onChanged: group.onAllChanged,
            labelText: all,
          ),
        for (final item in group.items)
          CivicCheckbox(
            key: ObjectKey(item.value),
            value: item.checked,
            onChanged: item.onChanged,
            labelText: labelOf(item.value),
            helperText: helperOf?.call(item.value),
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      );
  }
}
