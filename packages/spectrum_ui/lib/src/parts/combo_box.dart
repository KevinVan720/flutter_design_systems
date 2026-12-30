import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'field.dart';
import 'menu.dart';
import 'option_views.dart';
import 'text_field.dart';

/// A field that is typed in and shows the choices that match under it.
///
/// For a few choices take a `SpectrumPicker`.
///
/// ```dart
/// SpectrumComboBox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumComboBox<T extends Object> extends StatelessWidget {
  /// A field that finds one of [options], or one that [search] finds.
  const SpectrumComboBox({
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
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.size,
    this.controller,
    this.focusNode,
    this.style,
    this.menuStyle,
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

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether words that are no choice go again as the field is left.
  final bool requireSelection;

  /// Whether a choice can be made; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// text, the corner and the least size.
  final SpectrumStyle? style;

  /// The list's look over [SpectrumThemeData.menuStyle].
  final SpectrumStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final columns = SpectrumMenuColumns(ticks: true, icons: iconOf != null);
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      loadingBuilder: spectrumOptionsLoading,
      errorBuilder: (context, error) =>
          spectrumOptionsFailed(context, error, style: menuStyle),
      emptyBuilder: spectrumOptionsNone,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => SpectrumTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        enabled: enabled,
        size: own,
        onSubmitted: (_) => field.submit(),
        style: style,
        suffix: SpectrumFieldKeySlot(
          // The field is what opens the list: a press here is one on it.
          child: SpectrumFieldKey(
            sign: SpectrumOpenMark(size: own),
            size: own,
            states: {
              if (!enabled) WidgetState.disabled,
              if (field.isOpen) WidgetState.hovered,
            },
          ),
        ),
      ),
      optionBuilder: (context, option, states) => SpectrumMenuRow(
        label: Text(displayStringForOption(option)),
        description: descriptionOf?.call(option),
        leading: iconOf?.call(option),
        states: states,
        chosen: option == value,
        columns: columns,
        size: own,
        style: menuStyle,
        isRingInside: true,
      ),
      surfaceBuilder: (context, list) =>
          SpectrumOptionsPiece(style: menuStyle, child: list),
    );
  }

  static String _words(Object? value) => value.toString();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'requireSelection',
        ),
      )
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
