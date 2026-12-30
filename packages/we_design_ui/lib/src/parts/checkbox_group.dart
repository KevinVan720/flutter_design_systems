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

/// Rows with a round tick under one name, with a line of help or what is wrong
/// under them.
///
/// With a [selectAllLabel] a row over them turns all on or off; a bar says that
/// some are.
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
  /// A checkbox for each of [options].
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

  /// The choices.
  final List<T> options;

  /// The words of a choice.
  final String Function(T value) labelOf;

  /// What is on.
  final Set<T> value;

  /// Called with what is on after a press; null turns the group off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether a choice can be used; all can when null.
  final bool Function(T value)? isEnabled;

  /// Under each other, or in lines.
  final Axis direction;

  /// The group's name.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether at least one has to be on.
  final bool required;

  /// The words of a checkbox over the others that turns all on or off.
  final String? selectAllLabel;

  /// Its checkboxes' look over [WeThemeData.checkboxStyle].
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
