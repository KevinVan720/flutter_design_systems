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

/// A field for a password: dots, and an eye that shows the letters. They are
/// dots again when the field loses the focus.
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

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// What stands before the text: an icon.
  final Widget? prefix;

  /// Called with the text at each change.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the reader is done with it.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What a password manager can fill in; take [AutofillHints.newPassword]
  /// where an account is made.
  final Iterable<String> autofillHints;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether the letters are dots again when the field loses the focus.
  final bool hideOnBlur;

  /// How large it is; its form's size when null, and the middle one outside
  /// one.
  final AntSize? size;

  /// How its box looks; as its form says when null.
  final AntFieldVariant? variant;

  /// Its look over [AntThemeData.inputStyle].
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
