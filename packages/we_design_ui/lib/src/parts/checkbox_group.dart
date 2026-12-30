import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';
import 'list_group.dart';
import 'row_place.dart';

/// A question with several checkboxes.
///
/// With [selectAllLabel], a checkbox above them checks all of them.
///
/// ```dart
/// WeCheckboxGroup<String>(
///   labelText: 'Send me',
///   options: const ['Comments', 'Reminders'],
///   labelOf: (option) => option,
///   value: chosen,
///   onChanged: (next) => setState(() => chosen = next),
/// )
/// ```
///
/// {@category Inputs}
class WeCheckboxGroup<T> extends StatelessWidget {
  /// A group with a checkbox for each of [options].
  const WeCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The checked options.
  final Set<T> value;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be selected; all can when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether at least one must be checked. The label then has a mark.
  final bool required;

  /// The label of a checkbox above the options that checks all of them; null
  /// shows none.
  final String? selectAllLabel;

  /// The style of the checkboxes, over [WeThemeData.checkboxStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => weField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    mergeSemantics: false,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: labelText == null ? selectAllLabel : null,
      builder: (context, group) {
        final part = WePart(context, [
          WeTheme.of(context).listGroupStyle,
        ], const {});
        if (direction == Axis.horizontal) {
          return WeRowPlace.none(
            child: RawChipGroup(
              spacing: 24,
              children: [
                if (selectAllLabel case final all?)
                  WeCheckbox(
                    value: group.allChecked,
                    tristate: true,
                    onChanged: group.onAllChanged,
                    isError: group.isError,
                    label: Text(all),
                    style: style,
                  ),
                for (final item in group.items)
                  WeCheckbox(
                    value: item.checked,
                    onChanged: item.onChanged,
                    isError: group.isError,
                    label: Text(labelOf(item.value)),
                    style: style,
                  ),
              ],
            ),
          );
        }
        return WePanel(
          part: part,
          // The lines begin under the words.
          indent: 55,
          children: [
            if (selectAllLabel case final all?)
              WeCheckbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                isError: group.isError,
                label: Text(all),
                style: style,
              ),
            for (final item in group.items)
              WeCheckbox(
                value: item.checked,
                onChanged: item.onChanged,
                isError: group.isError,
                label: Text(labelOf(item.value)),
                style: style,
              ),
          ],
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
