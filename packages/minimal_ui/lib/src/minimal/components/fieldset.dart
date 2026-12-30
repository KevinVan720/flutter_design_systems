/// A group of controls with one label, and a group of checkboxes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/controls.dart' show minimalTapTargetHeight;
import '../helpers/field.dart';
import '../helpers/message_reveal.dart';
import '../localizations.dart';
import '../theme.dart';
import 'check.dart';

/// Controls that answer one question together, with one label, help text and
/// error.
///
/// While there is an [errorText], checkboxes, radios and fields in it get a red
/// border.
///
/// ```dart
/// MinimalFieldset(labelText: 'Notify me', children: [MinimalSwitch(value: mail, onChanged: setMail, label: Text('By email')), MinimalSwitch(value: push, onChanged: setPush, label: Text('By push'))])
/// ```
class MinimalFieldset extends StatelessWidget {
  /// A group of [children].
  const MinimalFieldset({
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

  /// The error text under it.
  final String? errorText;

  /// Whether an answer is needed: it shows an asterisk after the label. Your
  /// app checks the answer.
  final bool required;

  /// Whether it looks enabled. Disable the controls in it too.
  final bool enabled;

  /// Whether the controls stand below each other or in a row, which continues
  /// on the next line when it is full.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final set = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MinimalSpacing.s12,
            children: children,
          )
        : Wrap(
            spacing: MinimalSpacing.s24,
            runSpacing: MinimalSpacing.s12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          );
    final field = RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      requiredHint: words.required,
      builder: (context, parts) {
        final legend = parts.label;
        final help = parts.helper;
        final wrong = parts.error;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (legend != null)
              DefaultTextStyle(
                style: t.body.medium.c(t.foreground),
                child: Row(
                  children: [
                    Flexible(child: legend),
                    if (parts.required)
                      ExcludeSemantics(
                        child: Text(
                          ' *',
                          style: t.body.medium.c(t.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            if (help != null)
              Padding(
                padding: const EdgeInsets.only(top: MinimalSpacing.s4),
                child: DefaultTextStyle(
                  style: t.bodySmall.c(t.mutedForeground),
                  child: help,
                ),
              ),
            if (legend != null || help != null)
              const SizedBox(height: MinimalSpacing.s12),
            MinimalFieldErrorScope(
              wrong: parts.isError,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: parts.control,
              ),
            ),
            // The line grows open and fades in (and out), never jumps.
            MinimalMessageReveal(
              id: parts.errorText,
              child: wrong == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: MinimalSpacing.s12),
                      child: DefaultTextStyle(
                        style: t.bodySmall.c(t.destructiveText),
                        child: wrong,
                      ),
                    ),
            ),
          ],
        );
      },
      child: set,
    );
    return enabled ? field : Opacity(opacity: t.disabledOpacity, child: field);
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

/// Checkboxes for one question, any number of them checked. With a
/// [selectAllLabel], a checkbox above them checks or clears all.
///
/// Keep the checked options yourself in [value], or leave it null and give only
/// an [initialValue].
///
/// ```dart
/// MinimalCheckboxGroup<String>(labelText: 'Sidebar', options: const ['Recents', 'Home'], labelOf: (o) => o, value: shown, onChanged: setShown)
/// ```
class MinimalCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of the [options].
  const MinimalCheckboxGroup({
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

  /// The error text under it.
  final String? errorText;

  /// Whether an answer is needed: it shows an asterisk after the label. Your
  /// app checks the answer.
  final bool required;

  /// Whether an option can be used; null for all of them.
  final bool Function(T option)? isEnabled;

  /// The label of a checkbox above the options that checks or clears all; null
  /// for none.
  final String? selectAllLabel;

  /// Whether the checkboxes stand below each other or in a row, which continues
  /// on the next line when it is full.
  final Axis direction;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final legend = labelText != null || helperText != null || errorText != null;
    return MinimalFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      children: [
        RawCheckboxGroup<T>(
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
                _MinimalCheckLine(
                  label: labelOf(item.value),
                  value: item.checked,
                  onChanged: item.onChanged,
                  invalid: group.isError,
                ),
            ];
            // Each line stands as tall as its press target: the targets
            // meet, and the lines need no space of their own between them.
            final set = direction == Axis.vertical
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: boxes,
                  )
                : Wrap(spacing: MinimalSpacing.s24, children: boxes);
            if (all == null) return set;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MinimalCheckLine(
                  label: all,
                  value: group.allChecked ?? false,
                  mixed: group.allChecked == null,
                  onChanged: group.onAllChanged,
                  invalid: group.isError,
                ),
                // The options stand under the parent, indented by its box
                // and gap.
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 16 + MinimalSpacing.s12,
                  ),
                  child: set,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(IterableProperty<T>('initialValue', initialValue))
      ..add(
        ObjectFlagProperty<String Function(T option)>.has('labelOf', labelOf),
      )
      ..add(
        ObjectFlagProperty<bool Function(T option)?>.has(
          'isEnabled',
          isEnabled,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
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

// One option: its box, and its words beside it (a tap on them checks it
// too), the box centred on the words' first line.
class _MinimalCheckLine extends StatelessWidget {
  const _MinimalCheckLine({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.invalid,
    this.mixed = false,
  });

  final String label;
  final bool value;
  final bool mixed;
  final ValueChanged<bool?>? onChanged;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onChanged = this.onChanged;
    final style = t.body.c(onChanged == null ? t.textTertiary : t.foreground);
    final line = MediaQuery.textScalerOf(context)
        .scale((style.fontSize ?? 14) * (style.height ?? 1.4));
    // The box's target is taller than the box and grows toward the end, over
    // the words' start: the words stand 12 after the box itself, and the box
    // centres on their first line.
    final target = minimalTapTargetHeight(context);
    final box = MinimalCheckbox(
      value: value,
      mixed: mixed,
      semanticLabel: label,
      invalid: invalid,
      onChanged: onChanged == null ? null : (next) => onChanged(next),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: target),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 16 + MinimalSpacing.s12,
              top: math.max(0, (target - line) / 2),
            ),
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onChanged == null ? null : () => onChanged(!value),
                child: Text(label, style: style),
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: math.max(0, (line - target) / 2),
            child: box,
          ),
        ],
      ),
    );
  }
}
