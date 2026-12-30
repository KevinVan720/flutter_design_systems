import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputAction, TextInputType;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'input.dart';

/// A text field for a password, with a button to show it.
///
/// ```dart
/// AntPassword(labelText: 'Password', onSubmitted: (_) => signIn())
/// ```
///
/// {@category Inputs}
class AntPassword extends StatefulWidget {
  /// A field for a password.
  const AntPassword({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefix,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    this.autofocus = false,
    this.required = false,
    this.hideOnBlur = true,
    this.size,
    this.variant,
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

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// What is before the text, such as an icon.
  final Widget? prefix;

  /// Called with the text when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// What a password manager can fill in. For a new account, use
  /// [AutofillHints.newPassword].
  final Iterable<String> autofillHints;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether the password is hidden again when the field loses the focus.
  final bool hideOnBlur;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  @override
  State<AntPassword> createState() => _AntPasswordState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntPasswordState extends State<AntPassword> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'AntPassword'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: _focus,
    hideOnBlur: widget.hideOnBlur,
    builder: (context, password) => AntInput(
      controller: widget.controller,
      focusNode: _focus,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      semanticLabel: widget.semanticLabel,
      prefix: widget.prefix,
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
      variant: widget.variant,
      style: widget.style,
      suffix: _eye(password),
    ),
  );

  Widget _eye(RawPasswordDetails password) => AntReach(
    child: RawButton(
      onPressed: widget.enabled ? password.toggle : null,
      semanticLabel: password.toggleLabel,
      semanticSelected: !password.obscured,
      mouseCursor: AntPart.cursor(const [], enabled: widget.enabled),
      builder: (context, states, _) {
        final part = AntPart(context, const [], states);
        final c = part.colors;
        final phone = part.isMobile;
        return AntPressable(
          // It is as high as the field's line, which keeps its height.
          minSize: Size.zero,
          child: part.surface(
            AntFace(radius: part.corners.xs, focusGap: phone ? 0 : 2),
            child: Padding(
              padding: EdgeInsets.all(phone ? 4 : 0),
              child: AntIcon(
                phone
                    ? (password.obscured ? AntMarks.eyeInvisible : AntMarks.eye)
                    : (password.obscured
                          ? AntIcons.eyeInvisibleOutlined
                          : AntIcons.eyeOutlined),
                size: phone ? 15 : null,
                color: part.isDisabled
                    ? c.textQuaternary
                    : part.isHovered || part.isPressed || phone
                    ? c.text
                    : c.textTertiary,
              ),
            ),
          ),
        );
      },
    ),
  );
}
