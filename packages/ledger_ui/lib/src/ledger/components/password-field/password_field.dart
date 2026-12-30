/// A text field for a password.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../icon-button/icon_button.dart';
import '../../style.dart';
import '../text-field/text_field.dart';

import '../../parts/end_glyph.dart';

/// A text field for a password, with a button that shows it.
///
/// ```dart
/// LedgerPasswordField(labelText: 'Password', helperText: 'At least 12 characters', controller: password)
/// ```
class LedgerPasswordField extends StatefulWidget {
  /// A password field labelled [labelText].
  const LedgerPasswordField({
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.controller,
    this.focusNode,
    this.isRequired = false,
    this.enabled = true,
    this.hideOnBlur = false,
    this.autofocus = false,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.style,
    super.key,
  });

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether something must be typed.
  final bool isRequired;

  /// Whether it can be used.
  final bool enabled;

  /// Whether a password that is shown is hidden again when the field loses the
  /// focus.
  final bool hideOnBlur;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a form and returns an error text, or null when it is
  /// right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] is called before the form is sent; null follows the form.
  final AutovalidateMode? autovalidateMode;

  /// Its style, over [LedgerComponentThemes.textField]. `sideColor` is the line
  /// below the text.
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'isRequired'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(FlagProperty('hideOnBlur', value: hideOnBlur, ifTrue: 'hideOnBlur'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>>.has(
          'validator',
          validator,
        ),
      )
      ..add(ObjectFlagProperty<FormFieldSetter<String>>.has('onSaved', onSaved))
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  State<LedgerPasswordField> createState() => _LedgerPasswordFieldState();
}

class _LedgerPasswordFieldState extends State<LedgerPasswordField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: _focus,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => LedgerTextField(
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      controller: widget.controller,
      focusNode: _focus,
      isRequired: widget.isRequired,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      validator: widget.validator,
      onSaved: widget.onSaved,
      autovalidateMode: widget.autovalidateMode,
      style: widget.style,
      trailing: LedgerIconButton(
        LedgerRoleGlyph(
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
          password.obscured ? LucideIcons.eye : LucideIcons.eyeOff,
        ),
        semanticLabel: password.toggleLabel,
        onPressed: widget.enabled ? password.toggle : null,
      ),
    ),
  );
}
