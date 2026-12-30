import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'field.dart';

/// Checkboxes under one name, with a line of help or what is wrong under them.
///
/// With a [selectAllLabel] a checkbox over them turns all on or off; a dash
/// says that some are.
///
/// ```dart
/// HyperCheckboxGroup<String>(
///   labelText: 'Send me',
///   options: const ['Comments', 'Reminders'],
///   labelOf: (option) => option,
///   value: chosen,
///   onChanged: (next) => setState(() => chosen = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const HyperCheckboxGroup({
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

  /// Its checkboxes' look over [HyperThemeData.checkboxStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => hyperField(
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
        final boxes = RawChipGroup(
          direction: direction,
          spacing: direction == Axis.vertical ? 12 : 22,
          children: [
            for (final item in group.items)
              HyperCheckbox(
                value: item.checked,
                onChanged: item.onChanged,
                isError: group.isError,
                label: Text(labelOf(item.value)),
                style: style,
              ),
          ],
        );
        final all = selectAllLabel;
        if (all == null) return hyperUnderName(labelText, boxes);
        return hyperUnderName(
          labelText,
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HyperCheckbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                isError: group.isError,
                label: Text(all),
                style: style,
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 33),
                child: boxes,
              ),
            ],
          ),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
