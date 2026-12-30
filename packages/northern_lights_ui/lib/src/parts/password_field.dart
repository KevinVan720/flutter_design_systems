import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'text_field.dart';
import 'well.dart';

/// A field for a password, with a button that shows it.
///
/// ```dart
/// AuroraPasswordField(
///   labelText: 'Password',
///   onSubmitted: (_) => signIn(),
/// )
/// ```
///
/// {@category Inputs}
class AuroraPasswordField extends StatefulWidget {
  /// A field for a password.
  const AuroraPasswordField({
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
    this.style,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// What a password manager can fill in. Use [AutofillHints.newPassword] for a
  /// new account.
  final Iterable<String> autofillHints;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// Its style, over [AuroraThemeData.textFieldStyle]: the light below the
  /// caret, the background, the text, the corners, the space inside and the
  /// smallest size.
  final AuroraStyle? style;

  @override
  State<AuroraPasswordField> createState() => _AuroraPasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraPasswordFieldState extends State<AuroraPasswordField> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'AuroraPasswordField'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: _focus,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => AuroraTextField(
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
      style: widget.style,
      trailing: AuroraFieldButton(
        icon: AuroraTheme.glyph(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        isSelected: !password.obscured,
        onPressed: widget.enabled ? password.toggle : null,
      ),
    ),
  );
}
