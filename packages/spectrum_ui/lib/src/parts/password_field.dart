import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'text_field.dart';

/// A text field for a password, with a button to show it.
///
/// ```dart
/// SpectrumPasswordField(
///   labelText: 'Password',
///   onSubmitted: (_) => signIn(),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumPasswordField extends StatefulWidget {
  /// A field for a password.
  const SpectrumPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.autofocus = false,
    this.required = false,
    this.hideOnBlur = true,
    this.size,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// What a password manager can fill in. Use [AutofillHints.newPassword] when
  /// an account is created.
  final Iterable<String> autofillHints;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `mouseCursor`.
  final SpectrumStyle? style;

  @override
  State<SpectrumPasswordField> createState() => _SpectrumPasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumPasswordFieldState extends State<SpectrumPasswordField> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'SpectrumPasswordField'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: _focus,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => SpectrumTextField(
      controller: widget.controller,
      focusNode: _focus,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      semanticLabel: widget.semanticLabel,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      required: widget.required,
      obscureText: password.obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      size: widget.size,
      style: widget.style,
      suffix: SpectrumFieldButton(
        icon: SpectrumIcon(
          password.obscured
              ? SpectrumIcons.visibility
              : SpectrumIcons.visibilityOff,
        ),
        size: widget.size,
        semanticLabel: password.toggleLabel,
        isSelected: !password.obscured,
        onPressed: widget.enabled ? password.toggle : null,
      ),
    ),
  );
}
