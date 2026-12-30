import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../checkbox/checkbox.dart';
import '../text-field/text_field.dart';

/// A field for a password, with a "Show password" checkbox under it.
///
/// ```dart
/// CivicPasswordField(
///   labelText: 'Password',
///   helperText: 'At least 10 characters',
///   errorText: passwordError,
///   onChanged: (value) => password = value,
/// )
/// ```
class CivicPasswordField extends StatefulWidget {
  /// A field for a password.
  const CivicPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isNewPassword = false,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the user chooses a new password. The device then offers to make
  /// and save one.
  final bool isNewPassword;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Called with the text while it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses the button for done on the
  /// keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The style of the text field, over [CivicThemeData.textFieldStyle]. The
  /// checkbox uses [CivicThemeData.checkboxStyle].
  ///
  /// Doesn't use `iconSize`.
  final CivicStyle? style;

  @override
  State<CivicPasswordField> createState() => _CivicPasswordFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'isNewPassword',
          value: isNewPassword,
          ifTrue: 'new password',
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicPasswordFieldState extends State<CivicPasswordField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawPasswordReveal(
      focusNode: _focus,
      builder: (context, password) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s8,
        children: [
          CivicTextField(
            controller: widget.controller,
            focusNode: _focus,
            labelText: widget.labelText,
            helperText: widget.helperText,
            errorText: widget.errorText,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            obscureText: password.obscured,
            keyboardType: TextInputType.visiblePassword,
            autofillHints: [
              widget.isNewPassword
                  ? AutofillHints.newPassword
                  : AutofillHints.password,
            ],
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: widget.style,
          ),
          CivicCheckbox(
            value: !password.obscured,
            labelText: words.showPasswordLabel,
            onChanged: widget.enabled ? (_) => password.toggle() : null,
          ),
        ],
      ),
    );
  }
}
