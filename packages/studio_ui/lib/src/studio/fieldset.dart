/// A group of controls with one label, and a group of checkboxes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'choices.dart';
import 'entry.dart' show StudioFormField;
import 'theme.dart';

/// A group of controls that belong to one question, with a label above and a
/// help or error text below. A screen reader reads the label as the name of the
/// group. With an error, all controls inside show it.
///
/// ```dart
/// StudioFieldset(labelText: 'Monitor', children: [StudioSwitch(value: talkback, onChanged: setTalkback, semanticLabel: 'Talkback')])
/// ```
class StudioFieldset extends StatelessWidget {
  /// A group of [children].
  const StudioFieldset({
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

  /// Whether an answer is needed, which a screen reader says.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the controls stand in a column or in a row that wraps.
  final Axis direction;

  @override
  Widget build(BuildContext context) => StudioFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    isRequired: required,
    enabled: enabled,
    child: direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: StudioSpacing.large,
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

/// Checkboxes for one question, of which any number can be checked. With
/// [selectAllLabel] a checkbox above them checks or unchecks all that can be
/// used; it shows a dash when only some are checked.
///
/// Give [value], or let it keep the checked options by itself, from
/// [initialValue].
///
/// ```dart
/// StudioCheckboxGroup<String>(labelText: 'Export', options: const ['MP3', 'WAV'], labelOf: (o) => o, value: formats, onChanged: setFormats)
/// ```
class StudioCheckboxGroup<T> extends StatelessWidget {
  /// Checkboxes for [options].
  const StudioCheckboxGroup({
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

  /// The checked options; null keeps them inside.
  final Set<T>? value;

  /// The options checked at first, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options, in their order; null disables all.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it, as the question.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it. All checkboxes show the error too.
  final String? errorText;

  /// Whether an answer is needed, which a screen reader says.
  final bool required;

  /// Whether an option can be changed; null allows all.
  final bool Function(T option)? isEnabled;

  /// The label of a checkbox for all options, as "Select all"; null has none.
  final String? selectAllLabel;

  /// Whether the options stand in a column or in a row that wraps.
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
            StudioCheckRow(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: StudioSpacing.large, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudioCheckRow(
              label: Text(all),
              value: group.allChecked ?? false,
              mixed: group.allChecked == null,
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options stand under the parent, indented by its key and
            // gap.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: StudioCheckbox.size + StudioSpacing.medium,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return StudioFieldset(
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      );
  }
}
