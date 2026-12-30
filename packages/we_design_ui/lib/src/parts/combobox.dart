import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart' show weSide;
import 'option_views.dart';
import 'select.dart';
import 'text_field.dart';

/// A field that is typed in and shows the choices that match under it.
///
/// For a few choices take a [WeSelect].
///
/// ```dart
/// WeCombobox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class WeCombobox<T extends Object> extends StatelessWidget {
  /// A field that finds one of [options], or one that [search] finds.
  const WeCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _words,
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

  /// Finds the choices for what is typed, in place of matching [options]. The
  /// list says that they are on their way, or that they did not come.
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long typing has to rest before [search] runs; at every letter when
  /// null.
  final Duration? debounceDuration;

  /// The words of a choice; typing is matched with them.
  final String Function(T option) displayStringForOption;

  /// Called with the choice made; null turns the list off.
  final ValueChanged<T>? onSelected;

  /// The choice that holds.
  final T? value;

  /// Its name, before what is in it.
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

  /// Its look over [WeThemeData.textFieldStyle]: the ground,
  /// its edge, the words, the corner and the padding.
  final WeStyle? style;

  /// The list's look over [WeThemeData.menuStyle].
  final WeStyle? menuStyle;

  static String _words(Object? value) => value.toString();

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      loadingBuilder: weOptionsLoading,
      errorBuilder: (context, error) =>
          weOptionsFailed(context, error, style: menuStyle),
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => WeTextField(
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
        // It ends where the arrow of a select does.
        trailing: Align(
          widthFactor: 0.75,
          heightFactor: 1,
          child: WeTheme.glyph(
            context,
            field.isOpen ? RawGlyph.collapse : RawGlyph.expand,
          ),
        ),
      ),
      optionBuilder: (context, option, states) => WeMenuRow(
        label: Text(displayStringForOption(option)),
        states: states,
        chosen: option == value,
        lined: true,
        style: menuStyle,
      ),
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: weOptions(list, style: menuStyle),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: weSide, vertical: 12),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
