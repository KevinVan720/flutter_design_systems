/// Controls with one label, and a group of checkboxes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../checkbox/checkbox.dart';

/// Controls that answer one question, with one label, help text and error text.
///
/// ```dart
/// LedgerFieldset(labelText: 'Notify me', children: [LedgerSwitch(value: email, onChanged: setEmail, semanticLabel: 'By email')])
/// ```
class LedgerFieldset extends StatelessWidget {
  /// A group of [children].
  const LedgerFieldset({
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

  /// Whether an answer is required.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the controls are below each other or side by side.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final set = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          )
        : Wrap(
            spacing: LedgerSpacing.s24,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
    final note = t.bodySmall.sized(12).line(16);
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      builder: (context, parts) {
        final legend = parts.labelText;
        return Padding(
          padding: const EdgeInsets.only(top: LedgerSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LedgerSpacing.s4,
            children: [
              if (legend != null)
                // The group's name is the legend; it is not read twice.
                ExcludeSemantics(
                  child: Text(
                    '${upperCaseFor(legend, Localizations.maybeLocaleOf(context))}${parts.required ? ' *' : ''}',
                    style: t.label.colored(
                      parts.enabled ? t.textSecondary : t.textTertiary,
                    ),
                  ),
                ),
              parts.control,
              if (parts.isError && parts.error != null)
                DefaultTextStyle(
                  style: note.colored(t.over),
                  child: parts.error!,
                )
              else if (parts.helper case final help?)
                DefaultTextStyle(style: note, child: help),
            ],
          ),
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

/// A group of checkboxes, one for each of [options].
///
/// ```dart
/// LedgerCheckboxGroup<String>(labelText: 'Statements', options: const ['Monthly', 'Yearly'], labelOf: (o) => o, value: statements, onChanged: setStatements)
/// ```
class LedgerCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const LedgerCheckboxGroup({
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

  /// The checked options; change them in [onChanged]. Null keeps them by
  /// itself.
  final Set<T>? value;

  /// The options that are checked at first, without [value].
  final Set<T> initialValue;

  /// Called with the checked options; null disables it.
  final ValueChanged<Set<T>>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether an answer is required.
  final bool required;

  /// Whether an option can be checked; null allows every one.
  final bool Function(T option)? isEnabled;

  /// The label of a checkbox that checks them all; null shows none.
  final String? selectAllLabel;

  /// Whether the checkboxes are below each other or side by side.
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
        final boxes = [
          for (final item in group.items)
            LedgerCheckbox(
              value: item.checked,
              label: Text(labelOf(item.value)),
              isError: group.isError,
              onChanged: item.onChanged,
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: boxes,
              )
            : Wrap(spacing: LedgerSpacing.s24, children: boxes);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LedgerCheckbox(
              value: group.allChecked,
              tristate: true,
              label: Text(all),
              isError: group.isError,
              onChanged: group.onAllChanged,
            ),
            // The options under the parent's words: its box and gap in.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: _box + LedgerSpacing.s12,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return LedgerFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [group],
    );
  }

  // A checkbox's box.
  static const double _box = 20;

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
