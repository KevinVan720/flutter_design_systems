/// A question with several controls, and a group of checkboxes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../spacing.dart';
import 'form.dart';
import 'selection.dart';
import '../parts/state_bleed.dart';

/// Controls that answer one question together, with one label, help text and
/// error.
///
/// While there is an [errorText], the controls in it look wrong too.
///
/// ```dart
/// ExpressiveFieldset(labelText: 'Notify me', children: [ExpressiveSwitchRow(label: const Text('Messages'), value: messages, onChanged: setMessages, contentPadding: EdgeInsets.zero)])
/// ```
class ExpressiveFieldset extends StatelessWidget {
  /// A group of [children].
  const ExpressiveFieldset({
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
    super.key,
  });

  /// The controls.
  final List<Widget> children;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether an answer is needed. It shows an asterisk after the label; your
  /// app checks the answer.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the controls stand below each other or in a row, which continues
  /// on the next line when it is full.
  final Axis direction;

  @override
  Widget build(BuildContext context) => ExpressiveFormField(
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
            spacing: ExpressiveSpacing.s16,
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

/// A question with several checkboxes.
///
/// With [selectAllLabel], a checkbox above them checks all of them. Give
/// [value], or let it keep the checked options itself from [initialValue].
///
/// ```dart
/// ExpressiveCheckboxGroup<String>(labelText: 'Toppings', options: const ['Basil', 'Olives'], labelOf: (o) => o, value: toppings, onChanged: setToppings)
/// ```
class ExpressiveCheckboxGroup<T> extends StatelessWidget {
  /// Checkboxes for [options].
  const ExpressiveCheckboxGroup({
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
    super.key,
  });

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T option) labelOf;

  /// The checked options. When null, the group keeps them itself.
  final Set<T>? value;

  /// The options checked at first, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options, in the order of [options]; null disables
  /// all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it must be filled in.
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

  // A list item's 16 dp padding round each line's box and words; the line's
  // state layer reaches that far past the column's keyline, the box and the
  // words staying on it.
  static const double _bleed = ExpressiveSpacing.s16;
  static const EdgeInsets _row = EdgeInsets.symmetric(horizontal: _bleed);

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
            StateBleed(
              by: _bleed,
              child: ExpressiveCheckboxRow(
                label: Text(labelOf(item.value)),
                value: item.checked,
                isError: group.isError,
                contentPadding: _row,
                onChanged: switch (item.onChanged) {
                  final change? => (next) => change(next),
                  null => null,
                },
              ),
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: ExpressiveSpacing.s16, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StateBleed(
              by: _bleed,
              child: ExpressiveCheckboxRow(
                label: Text(all),
                value: group.allChecked,
                tristate: true,
                isError: group.isError,
                contentPadding: _row,
                onChanged: switch (group.onAllChanged) {
                  final change? => (next) => change(next),
                  null => null,
                },
              ),
            ),
            // The options under the parent, their boxes under its label.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ExpressiveSpacing.s40,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return ExpressiveFieldset(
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
