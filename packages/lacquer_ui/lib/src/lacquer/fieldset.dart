/// Controls that answer one question together, and a group of checkboxes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'text_field.dart';
import 'theme.dart';

/// Controls that answer one question together, with one label, help text and
/// error text.
///
/// While there is an [errorText], the controls in it have the colour of errors
/// too.
///
/// ```dart
/// LacquerFieldset(labelText: 'Reading', children: [LacquerSwitchListTile(title: const Text('Dark pages'), value: night, onChanged: setNight, contentPadding: EdgeInsets.zero)])
/// ```
class LacquerFieldset extends StatelessWidget {
  /// A group of [children].
  const LacquerFieldset({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
  });

  /// The controls.
  final List<Widget> children;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether an answer is needed. The label then has a mark; your app checks
  /// the answer.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the controls stand below each other or in a row, which continues
  /// on the next line when it is full.
  final Axis direction;

  @override
  Widget build(BuildContext context) => LacquerField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    child: direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: LacquerSpacing.large,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}

/// A question with several checkboxes, each in a row.
///
/// With [selectAllLabel], a checkbox above them checks all of them.
///
/// Give it a [value], or only an [initialValue], and it keeps what is checked
/// itself.
///
/// ```dart
/// LacquerCheckboxGroup<String>(labelText: 'Shelves', options: const ['Reading', 'Read'], labelOf: (o) => o, value: shelves, onChanged: setShelves)
/// ```
class LacquerCheckboxGroup<T> extends StatelessWidget {
  /// A group with a checkbox for each of [options].
  const LacquerCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.isEnabled,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T option) labelOf;

  /// The checked options; null keeps them inside, starting with [initialValue].
  final Set<T>? value;

  /// The options checked at first, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether an answer is needed. The label then has a mark; your app checks
  /// the answer.
  final bool required;

  /// Whether an option can be used; null for all of them.
  final bool Function(T option)? isEnabled;

  /// The label of a checkbox for all options, as "Select all"; null has none.
  final String? selectAllLabel;

  /// Whether the checkboxes stand below each other or in a row, which continues
  /// on the next line when it is full.
  final Axis direction;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final legend = labelText != null || helperText != null || errorText != null;
    final group = RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legend ? null : semanticLabel,
      builder: (context, group) {
        final all = selectAllLabel;
        final rows = [
          for (final item in group.items)
            LacquerCheckboxListTile(
              title: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              contentPadding: EdgeInsets.zero,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: LacquerSpacing.large, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LacquerCheckboxListTile(
              title: Text(all),
              value: group.allChecked ?? false,
              mixed: group.allChecked == null,
              isError: group.isError,
              contentPadding: EdgeInsets.zero,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent, a step in at the start.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: LacquerSpacing.large,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return LacquerFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [group],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(ObjectFlagProperty<String Function(T)>.has('labelOf', labelOf))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(ObjectFlagProperty<bool Function(T)>.has('isEnabled', isEnabled))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
