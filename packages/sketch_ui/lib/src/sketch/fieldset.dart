/// Sketch's fieldset and checkbox group.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'parts/field_box.dart' show SketchOwnFocus;
import 'text_field.dart';
import 'theme.dart';

/// A group of controls for one question, with a label above and a help or error
/// text below. A screen reader reads the label as the name of the group. With
/// an [errorText], all controls inside show the error.
///
/// ```dart
/// SketchFieldset(labelText: 'Reminders', children: [SketchCheckbox(label: Text('By email'), value: mail, onChanged: setMail)])
/// ```
///
/// {@category Forms}
class SketchFieldset extends StatelessWidget {
  /// A group of [children].
  const SketchFieldset({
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

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether an answer is needed. It shows a mark after the label, and a screen
  /// reader says it.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the controls are in a column or in a row that wraps.
  final Axis direction;

  @override
  Widget build(BuildContext context) => SketchField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    child: SketchOwnFocus(
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            )
          : Wrap(
              spacing: SketchSpacing.large,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children,
            ),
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

/// Checkboxes for one question, of which any number can be checked.
/// [selectAllLabel] adds a checkbox above them for all options, which shows a
/// dash when only some are checked.
///
/// ```dart
/// SketchCheckboxGroup<String>(labelText: 'Bring', options: const ['Pencils', 'Paper'], labelOf: (o) => o, value: bring, onChanged: setBring)
/// ```
///
/// {@category Forms}
class SketchCheckboxGroup<T> extends StatelessWidget {
  /// Checkboxes for [options].
  const SketchCheckboxGroup({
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

  /// The checked options. If null, the group keeps them itself.
  final Set<T>? value;

  /// The options checked at first, if [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options, in their order; null disables all.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it. All checkboxes show the error too.
  final String? errorText;

  /// Whether an answer is needed. It shows a mark after the label, and a screen
  /// reader says it.
  final bool required;

  /// Whether an option can be used; null allows all.
  final bool Function(T option)? isEnabled;

  /// The label of a checkbox for all options, such as "Select all"; null shows
  /// none.
  final String? selectAllLabel;

  /// Whether the options are in a column or in a row that wraps.
  final Axis direction;

  /// The name for a screen reader, if there is no [labelText].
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
        final boxes = [
          for (final item in group.items)
            SketchCheckbox(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: boxes,
              )
            : Wrap(spacing: SketchSpacing.large, children: boxes);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SketchCheckbox(
              label: Text(all),
              value: group.allChecked,
              tristate: true,
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SketchSpacing.large,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return SketchFieldset(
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
