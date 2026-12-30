import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'dropdown.dart';
import 'field.dart';
import 'input.dart';
import 'options.dart';

/// A field that is typed in and shows the choices that match under it.
///
/// For a few choices take an [AntSelect].
///
/// ```dart
/// AntAutoComplete<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class AntAutoComplete<T extends Object> extends StatelessWidget {
  /// A field that finds one of [options], or one that [search] finds.
  const AntAutoComplete({
    super.key,
    required this.onSelected,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _words,
    this.descriptionOf,
    this.iconOf,
    this.value,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefix,
    this.allowClear = false,
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.size,
    this.variant,
    this.controller,
    this.focusNode,
    this.style,
    this.popupStyle,
  });

  /// Called with the choice made.
  final ValueChanged<T>? onSelected;

  /// The choices.
  final Iterable<T> options;

  /// Finds the choices for what is typed, in place of matching [options]. The
  /// list says that they are on their way, or that they did not come.
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long typing has to rest before [search] runs; at every letter when
  /// null.
  final Duration? debounceDuration;

  /// A choice's words.
  final String Function(T option) displayStringForOption;

  /// A line under a choice's words in the list.
  final String? Function(T option)? descriptionOf;

  /// An icon before a choice's words in the list.
  final Widget? Function(T option)? iconOf;

  /// The one chosen.
  final T? value;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// What a screen reader calls it, where no [labelText] shows a name.
  final String? semanticLabel;

  /// What stands before the text: an icon.
  final Widget? prefix;

  /// Whether a cross empties it once there is something in it.
  final bool allowClear;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether words that are no choice go again as the field is left.
  final bool requireSelection;

  /// Whether a choice can be made; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// How large it is; its form's size when null, and the middle one outside
  /// one.
  final AntSize? size;

  /// How its box looks; as its form says when null.
  final AntFieldVariant? variant;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// The list's look over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  static String _words(Object? value) => value.toString();

  @override
  Widget build(BuildContext context) => RawCombobox<T>(
    options: options,
    search: search,
    debounceDuration: debounceDuration,
    loadingBuilder: antOptionsLoading,
    errorBuilder: (context, error) =>
        antOptionsFailed(context, error, style: popupStyle),
    emptyBuilder: antOptionsNone,
    value: value,
    onSelected: onSelected,
    displayStringForOption: displayStringForOption,
    requireSelection: requireSelection,
    isOptionEnabled: isOptionEnabled,
    highlightFollowsPointer: true,
    controller: controller,
    focusNode: focusNode,
    semanticLabel: labelText ?? semanticLabel,
    fieldBuilder: (context, field) => AntInput(
      controller: field.controller,
      focusNode: field.focusNode,
      labelText: labelText,
      semanticLabel: semanticLabel,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      prefix: prefix,
      allowClear: allowClear,
      required: required,
      enabled: enabled,
      size: size,
      variant: variant,
      onSubmitted: (_) => field.submit(),
      style: style,
    ),
    optionBuilder: (context, option, states) => AntRow(
      label: Text(displayStringForOption(option)),
      description: descriptionOf?.call(option),
      leading: iconOf?.call(option),
      icons: iconOf != null,
      chosen: option == value,
      strongWhenChosen: true,
      states: antOptionStates(states),
      style: popupStyle,
    ),
    surfaceBuilder: (context, list) =>
        AntOptionsPiece(style: popupStyle, child: list),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
