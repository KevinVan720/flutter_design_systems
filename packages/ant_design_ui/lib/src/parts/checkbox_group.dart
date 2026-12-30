import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';

/// A question with checkboxes, of which any number can be checked.
///
/// ```dart
/// AntCheckboxGroup<String>(
///   labelText: 'Send me',
///   options: const ['Comments', 'Reminders'],
///   labelOf: (option) => option,
///   value: chosen,
///   onChanged: (next) => setState(() => chosen = next),
/// )
/// ```
///
/// {@category Inputs}
class AntCheckboxGroup<T> extends StatelessWidget {
  /// A group with a checkbox for each of [options].
  const AntCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.horizontal,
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

  /// Whether the checkboxes are in a row or below each other.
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

  /// The label of a checkbox above the others that checks or clears all of
  /// them; null for none.
  final String? selectAllLabel;

  /// The style of each checkbox, over [AntThemeData.checkboxStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final all = selectAllLabel;
    return antField(
      group: true,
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
            spacing: part.isMobile
                ? (direction == Axis.vertical ? 8 : 16)
                : part.metrics.xs,
            children: [
              for (final item in group.items)
                AntCheckbox(
                  value: item.checked,
                  onChanged: item.onChanged,
                  isError: group.isError,
                  label: Text(labelOf(item.value)),
                  style: style,
                ),
            ],
          );
          if (all == null) return boxes;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: part.metrics.xs,
            children: [
              AntCheckbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                isError: group.isError,
                label: Text(all),
                style: style,
              ),
              boxes,
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
