import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart' show nothingWellFace;

/// A field for a code that was sent, with a box for each character. A phone's
/// keyboard can fill it in from the message, and it can be pasted.
///
/// ```dart
/// NothingOtpField(
///   labelText: 'Code from your mail',
///   length: 6,
///   onCompleted: check,
/// )
/// ```
///
/// {@category Inputs}
class NothingOtpField extends StatelessWidget {
  /// A field for a code of [length] characters.
  const NothingOtpField({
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

  /// How many characters the code has.
  final int length;

  /// The controller of the code; null creates one.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the code so far when it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Whether dots replace the characters.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [NothingThemeData.textFieldStyle]: the background, the
  /// outline of the box that is being filled, the text and the corners.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final wrong = errorText != null;
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          const gap = 7.0;
          // The boxes grow narrower to fit, never past a character's room.
          final wide = math.max(
            scaler.scale(18),
            math.min(
              scaler.scale(20) + 24,
              (box.maxWidth - gap * (length - 1)) / length,
            ),
          );
          final tall = scaler.scale(24) + 26;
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
              slotBuilder: (context, slot) =>
                  _slot(context, layers, slot, Size(wide, tall), wrong: wrong),
            ),
          );
        },
      ),
    );
  }

  Widget _slot(
    BuildContext context,
    List<NothingStyle?> layers,
    RawOtpSlot slot,
    Size size, {
    required bool wrong,
  }) {
    final here = slot.active && slot.focused;
    final part = NothingPart(context, layers, {
      if (here) WidgetState.focused,
      // Of red boxes the one that the next figure goes to is not red, or nobody
      // sees which it is.
      if (wrong && !here) WidgetState.error,
      if (!enabled) WidgetState.disabled,
    });
    final c = part.colors;
    return NothingSurface(
      face: nothingWellFace(context, part),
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
                    part.ink(c.ink),
                  ),
                )
              : here
              ? SizedBox(
                  width: 1.5,
                  height: size.height * 0.42,
                  child: ColoredBox(color: c.ink),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
