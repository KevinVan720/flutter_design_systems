import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart' show auroraWellFace;

/// A field for a code that was sent: one box a character, the one being typed
/// lit from below.
///
/// The keyboard's code from a message fills it at once, and so does a paste.
///
/// ```dart
/// AuroraOtpField(
///   labelText: 'Code from your mail',
///   length: 6,
///   onCompleted: check,
/// )
/// ```
///
/// {@category Inputs}
class AuroraOtpField extends StatelessWidget {
  /// A field for [length] characters.
  const AuroraOtpField({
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

  /// Its text; its own when null.
  final RawOtpController? controller;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Called with the code so far as it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code once it is whole.
  final ValueChanged<String>? onCompleted;

  /// Its name, over it.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Whether dots stand for the characters.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its look over [AuroraThemeData.textFieldStyle]: the light of the box
  /// being typed in, the faces, the characters and the corner.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final wrong = errorText != null;
    return auroraField(
      layers: layers,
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
          return RawTapTargetPadding(
            minSize: Size(box.hasBoundedWidth ? box.maxWidth : 0, 0),
            alignment: AlignmentDirectional.centerStart,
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
    List<AuroraStyle?> layers,
    RawOtpSlot slot,
    Size size, {
    required bool wrong,
  }) {
    final here = slot.active && slot.focused;
    final part = AuroraPart(context, layers, {
      if (here) WidgetState.focused,
      if (wrong) WidgetState.error,
      if (!enabled) WidgetState.disabled,
    });
    final c = part.colors;
    return AuroraSurface(
      states: part.states,
      effects: part.effects,
      face: auroraWellFace(part),
      child: SizedBox.fromSize(
        size: size,
        child: Center(
          child: slot.filled
              ? Text(
                  slot.obscured ? '•' : slot.character,
                  maxLines: 1,
                  style: part.text(
                    part.theme.textTheme.title.copyWith(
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
