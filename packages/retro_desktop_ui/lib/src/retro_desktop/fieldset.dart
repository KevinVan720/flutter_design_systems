/// A group of fields, and a group of checkboxes.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'parts/face.dart';
import 'theme.dart';
import 'tokens.dart';

/// Several fields that belong together, in a frame with one title, one help text and one error.
///
/// Without a [labelText] there is no frame.
///
/// ```dart
/// RetroDesktopFieldset(labelText: 'Startup', children: [RetroDesktopCheckRow(label: Text('Sync on start'), value: sync, onChanged: setSync)])
/// ```
class RetroDesktopFieldset extends StatelessWidget {
  /// A group of [children].
  const RetroDesktopFieldset({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.direction = Axis.vertical,
  });

  /// The fields.
  final List<Widget> children;

  /// The title, in the line of the frame.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it must be filled in; there is a mark after the title.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the fields are below or beside each other.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final gap = RetroDesktopSpacing.s8 * t.density.horizontal;
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      builder: (context, parts) {
        final note = parts.isError && parts.errorText != null
            ? retroDesktopFieldNote(t, Text(parts.errorText!), error: true)
            : parts.helperText != null
            ? retroDesktopFieldNote(t, Text(parts.helperText!), error: false)
            : null;
        final body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            parts.control,
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: RetroDesktopSpacing.s6),
                child: ExcludeSemantics(child: note),
              ),
          ],
        );
        final legend = parts.labelText;
        if (legend == null) return body;
        return RetroDesktopGroupBox(
          // The frame's name is the group's: heard once, on the group.
          title: ExcludeSemantics(
            child: Text(parts.required ? '$legend *' : legend),
          ),
          child: body,
        );
      },
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            )
          : Wrap(
              spacing: gap * 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children,
            ),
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

/// Several checkboxes with one title, one help text and one error.
///
/// [selectAllLabel] adds a checkbox above them that checks all or none.
///
/// ```dart
/// RetroDesktopCheckboxGroup<String>(labelText: 'Show', options: const ['Hidden files', 'Extensions'], labelOf: (o) => o, value: shown, onChanged: setShown)
/// ```
class RetroDesktopCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const RetroDesktopCheckboxGroup({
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

  /// Returns the label of an option.
  final String Function(T option) labelOf;

  /// The checked options, if you keep the state yourself; null lets it keep its own.
  final Set<T>? value;

  /// The options that are checked at first, if you don't give [value].
  final Set<T> initialValue;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// The title.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; the checkboxes are then shown as wrong.
  final String? errorText;

  /// Whether it must be filled in.
  final bool required;

  /// Whether an option can be used; null for all.
  final bool Function(T option)? isEnabled;

  /// The label of the checkbox that checks all or none, such as "Select all"; null shows none.
  final String? selectAllLabel;

  /// Whether the checkboxes are below or beside each other.
  final Axis direction;

  /// The name for a screen reader, for a group without a [labelText].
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
            RetroDesktopCheckRow(
              label: Text(labelOf(item.value)),
              value: item.checked,
              isError: group.isError,
              onChanged: switch (item.onChanged) {
                final change? => (next) => change(next),
                null => null,
              },
            ),
        ];
        final set = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              )
            : Wrap(spacing: RetroDesktopSpacing.s16, children: rows);
        if (all == null) return set;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RetroDesktopCheckRow(
              label: Text(all),
              value: group.allChecked ?? false,
              mixed: group.allChecked == null,
              isError: group.isError,
              onChanged: switch (group.onAllChanged) {
                final change? => (next) => change(next),
                null => null,
              },
            ),
            // The options a branch in, as the machine's own trees stand.
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: RetroDesktopSpacing.s24,
              ),
              child: set,
            ),
          ],
        );
      },
    );
    return RetroDesktopFieldset(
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
