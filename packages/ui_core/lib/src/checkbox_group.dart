/// A group of checkboxes, with one that checks them all.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;

/// One checkbox of a [RawCheckboxGroup], for you to draw.
///
/// {@category Forms & fields}
@immutable
class RawCheckboxGroupItem<T> {
  /// Made by [RawCheckboxGroup].
  const RawCheckboxGroupItem({
    required this.value,
    required this.checked,
    required this.enabled,
    required this.onChanged,
  });

  /// The option it stands for.
  final T value;

  /// Whether it is checked.
  final bool checked;

  /// Whether it can be used.
  final bool enabled;

  /// The checkbox's `onChanged`; null while it is disabled.
  final ValueChanged<bool?>? onChanged;
}

/// What a [RawCheckboxGroup]'s builder gets to draw the checkboxes.
///
/// {@category Forms & fields}
@immutable
class RawCheckboxGroupDetails<T> {
  /// Made by [RawCheckboxGroup].
  const RawCheckboxGroupDetails({
    required this.items,
    required this.value,
    required this.allChecked,
    required this.onAllChanged,
    required this.enabled,
    required this.isError,
  });

  /// A checkbox for each option, in order.
  final List<RawCheckboxGroupItem<T>> items;

  /// The checked options, in order.
  final Set<T> value;

  /// The value of a "Select all" checkbox with `tristate`: true when all
  /// options are checked, false when none is, and null in between.
  final bool? allChecked;

  /// The `onChanged` of a "Select all" checkbox. It checks all options, or
  /// unchecks them when all are checked, but doesn't change disabled ones. Null
  /// when no option can be used.
  final ValueChanged<bool?>? onAllChanged;

  /// Whether any option can be used.
  final bool enabled;

  /// Whether to show the checkboxes as wrong, because a [RawInputDecorator]
  /// round the group has an error ([RawInputDecorator.isErrorOf]).
  final bool isError;
}

/// Builds the checkboxes of a [RawCheckboxGroup].
///
/// {@category Forms & fields}
typedef RawCheckboxGroupBuilder<T> = Widget Function(
  BuildContext context,
  RawCheckboxGroupDetails<T> group,
);

/// A group of checkboxes, one for each of [options].
///
/// It keeps the checked options itself, unless you give a [value]. Draw the
/// checkboxes in [builder], also a "Select all" if you want one, with
/// [RawCheckboxGroupDetails.allChecked] and
/// [RawCheckboxGroupDetails.onAllChanged].
///
/// For a label, a help text or an error, put the group in a
/// [RawInputDecorator].
///
/// ```dart
/// RawCheckboxGroup<String>(
///   options: const ['Mail', 'Text'],
///   initialValue: const {'Mail'},
///   onChanged: (checked) {},
///   builder: (context, group) => Column(
///     children: [
///       for (final item in group.items)
///         RawButton(
///           checked: item.checked,
///           onPressed: item.onChanged == null
///               ? null
///               : () => item.onChanged!(!item.checked),
///           semanticLabel: item.value,
///           builder: (context, states, _) => Text(item.value),
///         ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawCheckboxGroup<T> extends StatefulWidget {
  /// A checkbox for each of [options].
  const RawCheckboxGroup({
    super.key,
    required this.options,
    required this.builder,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.semanticLabel,
  });

  /// The options, in order.
  final List<T> options;

  /// Builds the checkboxes.
  final RawCheckboxGroupBuilder<T> builder;

  /// The checked options. Null lets the group keep them, from [initialValue]
  /// on.
  final Set<T>? value;

  /// The options checked at the start, when [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options when the user changes them; null disables
  /// the group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be used; null allows all.
  final bool Function(T value)? isEnabled;

  /// The group's name for a screen reader, when no [RawInputDecorator] round it
  /// gives one.
  final String? semanticLabel;

  @override
  State<RawCheckboxGroup<T>> createState() => _RawCheckboxGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<RawCheckboxGroupBuilder<T>>.has('builder', builder),
      )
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
      ..add(
        ObjectFlagProperty<bool Function(T value)>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _RawCheckboxGroupState<T> extends State<RawCheckboxGroup<T>> {
  late Set<T> _own = {...widget.initialValue};

  Set<T> get _checked => widget.value ?? _own;

  bool _enabled(T option) =>
      widget.onChanged != null && (widget.isEnabled?.call(option) ?? true);

  // The options in [next], in the options' order.
  void _set(Set<T> next) {
    final ordered = {
      for (final option in widget.options)
        if (next.contains(option)) option,
    };
    if (widget.value == null) setState(() => _own = ordered);
    widget.onChanged?.call(ordered);
  }

  @override
  Widget build(BuildContext context) {
    final checked = _checked;
    final value = {
      for (final option in widget.options)
        if (checked.contains(option)) option,
    };
    final items = [
      for (final option in widget.options)
        RawCheckboxGroupItem<T>(
          value: option,
          checked: value.contains(option),
          enabled: _enabled(option),
          onChanged: _enabled(option)
              ? (on) => _set(
                  (on ?? false)
                      ? {...value, option}
                      : ({...value}..remove(option)),
                )
              : null,
        ),
    ];
    final open = [
      for (final item in items)
        if (item.enabled) item.value,
    ];
    final all =
        widget.options.isNotEmpty && widget.options.every(value.contains);
    final details = RawCheckboxGroupDetails<T>(
      items: List.unmodifiable(items),
      value: Set.unmodifiable(value),
      allChecked: all ? true : (value.isEmpty ? false : null),
      onAllChanged: open.isEmpty
          ? null
          // Every enabled option checked: the press unchecks them; else it
          // checks them. Those turned off keep their state.
          : (_) => _set(
              open.every(value.contains)
                  ? ({...value}..removeAll(open))
                  : {...value, ...open},
            ),
      enabled: open.isNotEmpty,
      isError: RawInputDecorator.isErrorOf(context),
    );
    final child = widget.builder(context, details);
    final label = widget.semanticLabel;
    if (label == null) return child;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: child,
    );
  }
}
