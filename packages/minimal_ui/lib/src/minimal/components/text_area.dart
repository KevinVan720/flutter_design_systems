/// A text field for several lines.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import 'input.dart';

/// A text field for several lines, such as notes. It grows from [minLines] to
/// [maxLines] and then scrolls. Enter starts a new line.
///
/// ```dart
/// MinimalTextArea(labelText: 'Notes', hintText: 'Anything the team should know', controller: notes)
/// ```
class MinimalTextArea extends StatelessWidget {
  /// A text area with [labelText] above it.
  const MinimalTextArea({
    super.key,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.controller,
    this.onChanged,
    this.minLines = 3,
    this.maxLines = 8,
    this.enabled = true,
    this.readOnly = false,
    this.focusNode,
    this.suggestion,
    this.style,
    this.autofocus = false,
  }) : assert(minLines > 0 && maxLines >= minLines);

  /// The label above it.
  final String? labelText;

  /// Custom label content, as [MinimalTextField.label].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Custom hint content, as [MinimalTextField.hint].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content, as [MinimalTextField.helper].
  final Widget? helper;

  /// The error text under it; the border turns red.
  final String? errorText;

  /// Custom error content, as [MinimalTextField.error].
  final Widget? error;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// The fewest lines it shows.
  final int minLines;

  /// The most lines it grows to; then it scrolls.
  final int maxLines;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro minimal.readOnly}
  final bool readOnly;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// How the text could go on, as [MinimalTextField.suggestion].
  final String? suggestion;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => MinimalTextField(
    labelText: labelText,
    label: label,
    hintText: hintText,
    hint: hint,
    helperText: helperText,
    helper: helper,
    errorText: errorText,
    error: error,
    controller: controller,
    onChanged: onChanged,
    minLines: minLines,
    maxLines: maxLines,
    enabled: enabled,
    readOnly: readOnly,
    focusNode: focusNode,
    suggestion: suggestion,
    autofocus: autofocus,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    textCapitalization: TextCapitalization.sentences,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(IntProperty('minLines', minLines, defaultValue: 3))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 8))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}
