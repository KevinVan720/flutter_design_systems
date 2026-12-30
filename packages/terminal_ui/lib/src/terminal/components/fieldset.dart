/// Groups of controls in a form.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'selection.dart';

/// Controls that belong together, with one label, one help text and one error
/// text.
///
/// ```dart
/// TermFieldset(labelText: 'deploy', children: [TermSwitch(value: dryRun, onChanged: setDryRun, label: Text('dry run'))])
/// ```
class TermFieldset extends StatelessWidget {
  /// A group of [children].
  const TermFieldset({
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

  /// The label above them.
  final String? labelText;

  /// The help text under them.
  final String? helperText;

  /// The error text under them, in place of [helperText]. It marks every
  /// control too.
  final String? errorText;

  /// Whether an answer is needed.
  final bool required;

  /// Whether they can be used.
  final bool enabled;

  /// Whether they are below each other or side by side.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final set = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          )
        : Wrap(
            spacing: grid.cols(2),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      builder: (context, parts) {
        final legend = parts.label;
        final wrong = parts.error;
        final note = parts.isError && wrong != null
            ? DefaultTextStyle(
                style: theme.textStyle.copyWith(color: theme.danger),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The mark on the note's first line, as a terminal
                    // prints it.
                    ExcludeSemantics(
                      child: Text('${context.termGlyphs.cross} '),
                    ),
                    Flexible(child: wrong),
                  ],
                ),
              )
            : parts.helper == null
            ? null
            : DefaultTextStyle(style: theme.dimStyle, child: parts.helper!);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (legend != null)
              DefaultTextStyle(
                style: theme.boldStyle.copyWith(
                  color: parts.enabled ? theme.foreground : theme.rule,
                ),
                child: Row(
                  children: [
                    Flexible(child: legend),
                    if (parts.required)
                      ExcludeSemantics(
                        child: Text(
                          ' *',
                          style: theme.textStyle.copyWith(color: theme.danger),
                        ),
                      ),
                  ],
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: parts.control,
            ),
            ?note,
          ],
        );
      },
      child: set,
    );
  }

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

/// Checkboxes that belong together, with one label, of which any number can be
/// checked.
///
/// ```dart
/// TermCheckboxGroup<String>(labelText: 'targets', options: const ['linux', 'macos'], labelOf: (o) => o, value: targets, onChanged: setTargets)
/// ```
class TermCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const TermCheckboxGroup({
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

  /// The options.
  final List<T> options;

  /// The label of an option.
  final String Function(T option) labelOf;

  /// The checked options, if you keep them yourself; null leaves that to the
  /// group.
  final Set<T>? value;

  /// The options that begin checked, for a group without [value].
  final Set<T> initialValue;

  /// Called with the checked options; null disables them.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above them.
  final String? labelText;

  /// The help text under them.
  final String? helperText;

  /// The error text under them, in place of [helperText]. It marks every
  /// checkbox too.
  final String? errorText;

  /// Whether an answer is needed.
  final bool required;

  /// Whether an option can be checked; null allows all.
  final bool Function(T option)? isEnabled;

  /// The label of a checkbox that checks all of them; null shows none.
  final String? selectAllLabel;

  /// Whether they are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader, for a group without [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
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
            TermCheckbox(
              value: item.checked,
              label: Text(labelOf(item.value)),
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
            : Wrap(spacing: grid.cols(2), children: boxes);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TermCheckbox(
              value: group.allChecked,
              tristate: true,
              label: Text(all),
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent, its box's width in, as a tree
            // indents.
            Padding(
              padding: EdgeInsetsDirectional.only(start: grid.cols(4)),
              child: set,
            ),
          ],
        );
      },
    );
    return TermFieldset(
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
