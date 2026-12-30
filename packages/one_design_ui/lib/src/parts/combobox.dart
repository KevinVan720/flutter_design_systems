import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'select.dart';
import 'text_field.dart';

/// A field that is typed in and shows the choices that match under it.
///
/// For a few choices take an [OneSelect].
///
/// ```dart
/// OneCombobox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class OneCombobox<T extends Object> extends StatelessWidget {
  /// A field that finds one of [options].
  const OneCombobox({
    super.key,
    required this.options,
    required this.displayStringForOption,
    required this.onSelected,
    this.value,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.controller,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The choices.
  final Iterable<T> options;

  /// The words of a choice; typing is matched with them.
  final String Function(T option) displayStringForOption;

  /// Called with the choice made; null turns the list off.
  final ValueChanged<T>? onSelected;

  /// The choice that holds.
  final T? value;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether text that is no choice goes back to the last one when the field
  /// loses the focus.
  final bool requireSelection;

  /// Whether a choice can be made; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [OneThemeData.textFieldStyle]: the feel, the
  /// face, the words, the corner and the padding.
  final OneStyle? style;

  /// The list's look over [OneThemeData.menuStyle].
  final OneStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    return RawCombobox<T>(
      options: options,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => OneTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        enabled: enabled,
        onSubmitted: (_) => field.submit(),
        style: style,
        trailing: OneTheme.glyph(
          context,
          field.isOpen ? RawGlyph.collapse : RawGlyph.expand,
        ),
      ),
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => OneMenuRow(
        label: Text(displayStringForOption(option)),
        states: states,
        chosen: option == value,
        style: menuStyle,
      ),
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: OneMenuPanel(
          style: menuStyle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: list,
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
