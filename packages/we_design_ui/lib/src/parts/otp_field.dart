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

/// A field for a code that was sent: one block a character, with a green caret
/// in the one that is next.
///
/// The keyboard's code from a message fills it at once, and so does a paste.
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
  /// A field for [length] characters.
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

  /// How many characters the code has.
  final int length;

  /// Its text; its own when null.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the code so far as it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code once it is whole.
  final ValueChanged<String>? onCompleted;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Whether dots stand for the characters.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [WeThemeData.textFieldStyle]: the grounds, the
  /// characters and the corner.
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
