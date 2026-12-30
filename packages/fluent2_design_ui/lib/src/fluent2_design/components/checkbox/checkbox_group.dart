import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../field/field.dart';
import 'checkbox.dart';

/// Several check boxes under one question, with a label, a help text and an
/// error text.
///
/// ```dart
/// Fluent2CheckboxGroup<String>(labelText: 'Notify me about', options: const ['Mentions', 'Replies'], labelOf: (v) => v, value: notify, onChanged: (next) => setState(() => notify = next))
/// ```
class Fluent2CheckboxGroup<T> extends StatelessWidget {
  /// A check box for each of [options].
  const Fluent2CheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
  });

  /// The options, in order.
  final List<T> options;

  /// Returns the label of an option.
  final String Function(T value) labelOf;

  /// The checked options; when null, the group keeps them itself.
  final Set<T>? value;

  /// The options that are checked at first, without a [value].
  final Set<T> initialValue;

  /// Called with the checked options; null disables the group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be changed; all can when null.
  final bool Function(T value)? isEnabled;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text; null when all is well.
  final String? errorText;

  /// Whether a red asterisk shows that an answer is required.
  final bool required;

  /// The label of a box above the others that checks or unchecks them all; null
  /// shows none.
  final String? selectAllLabel;

  /// Whether the boxes are one below the other or side by side.
  final Axis direction;

  @override
  Widget build(BuildContext context) => Fluent2FormField(
    labelText: labelText,
    helperText: helperText,
    validationMessage: errorText,
    required: required,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      builder: (context, group) {
        final boxes = [
          for (final item in group.items)
            Fluent2Checkbox(
              key: ObjectKey(item.value),
              value: item.checked,
              onChanged: item.onChanged,
              label: Text(labelOf(item.value)),
            ),
        ];
        final list = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: boxes,
              )
            : Wrap(spacing: Fluent2Spacing.s, children: boxes);
        final all = selectAllLabel;
        if (all == null) return list;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Fluent2Checkbox(
              value: group.allChecked,
              onChanged: group.onAllChanged,
              label: Text(all),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: Fluent2Spacing.xxl,
              ),
              child: list,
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
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)?>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}
