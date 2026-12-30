import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'focus_line.dart';
import 'ground.dart';

/// A field for a code that was sent to the user, with a box for each character.
///
/// A code from a message or from the clipboard fills all of them.
///
/// ```dart
/// WeOtpField(
///   labelText: 'Code from your mail',
///   length: 6,
///   onCompleted: check,
/// )
/// ```
///
/// {@category Inputs}
class WeOtpField extends StatelessWidget {
  /// A field for a code with [length] characters.
  const WeOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The number of characters.
  final int length;

  /// The controller of the code; null creates one.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the code so far when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Whether the characters are shown as dots.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style of the boxes, over [WeThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows`,
  /// `foregroundColor` and `textStyle`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final wrong = errorText != null;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          const gap = 8.0;
          // The boxes grow narrower to fit, never past a character's room.
          final wide = math.max(
            scaler.scale(18),
            math.min(
              scaler.scale(20) + 28,
              (box.maxWidth - gap * (length - 1)) / length,
            ),
          );
          final tall = scaler.scale(24) + 32;
          return Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: RawOtpField(
              length: length,
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onCompleted: onCompleted,
              enabled: enabled,
              isError: wrong,
              obscureText: obscureText,
              autofocus: autofocus,
              semanticLabel: semanticLabel ?? labelText,
              // A code is read from left to right in every language.
              textDirection: TextDirection.ltr,
              layoutBuilder: (context, slots) => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: gap,
                children: slots,
              ),
              slotBuilder: (context, slot) => WeFocusLine(
                focused: slot.focused,
                builder: (context, line) => _slot(
                  context,
                  layers,
                  slot,
                  Size(wide, tall),
                  wrong: wrong,
                  line: line,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _slot(
    BuildContext context,
    List<WeStyle?> layers,
    RawOtpSlot slot,
    Size size, {
    required bool wrong,
    required bool line,
  }) {
    final here = slot.active && slot.focused;
    final part = WePart(context, layers, {
      if (here) WidgetState.focused,
      if (wrong) WidgetState.error,
      if (!enabled) WidgetState.disabled,
    });
    final c = part.colors;
    return WeSurface(
      face: part
          .face(
            WeFace(
              fill: WeGround.isCard(context) ? c.fill : c.card,
              radius: part.corners.control,
            ),
          )
          .copyWith(focus: here && line),
      child: SizedBox.fromSize(
        size: size,
        child: Center(
          child: slot.filled
              ? Text(
                  slot.obscured ? '•' : slot.character,
                  maxLines: 1,
                  style: part.text(
                    part.type.title.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    part.ink(part.isError ? c.danger : c.ink),
                  ),
                )
              : here
              ? SizedBox(
                  width: 2,
                  height: size.height * 0.42,
                  child: ColoredBox(color: c.accent),
                )
              : null,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length, defaultValue: 6))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
