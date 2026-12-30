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

/// A text field for a code, such as one from a text message, with a box for
/// each character.
///
/// A pasted code, or one that the keyboard suggests, fills all boxes.
///
/// ```dart
/// SpectrumOtpField(
///   labelText: 'Code from your mail',
///   length: 6,
///   onCompleted: check,
/// )
/// ```
///
/// {@category Inputs}
class SpectrumOtpField extends StatelessWidget {
  /// A field for a code with [length] characters.
  const SpectrumOtpField({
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

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius`,
  /// `shadows`, `foregroundColor` and `textStyle`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final wrong = errorText != null;
    final own = SpectrumFormScope.sizeOf(context, null);
    return spectrumField(
      size: own,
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
              scaler.scale(20) + 24,
              (box.maxWidth - gap * (length - 1)) / length,
            ),
          );
          final tall =
              scaler.scale(24) +
              (SpectrumTheme.of(context).textTheme.scale.factor > 1 ? 26 : 16);
          return Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: _Ring(
              builder: (context, ring) => RawOtpField(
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
                slotBuilder: (context, slot) => _slot(
                  context,
                  layers,
                  slot,
                  Size(wide, tall),
                  wrong: wrong,
                  ring: ring,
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
    List<SpectrumStyle?> layers,
    RawOtpSlot slot,
    Size size, {
    required bool wrong,
    required bool ring,
  }) {
    final here = slot.active && slot.focused;
    final part = SpectrumPart(context, layers, {
      if (here) WidgetState.focused,
      if (wrong) WidgetState.error,
      if (!enabled) WidgetState.disabled,
    });
    final c = part.colors;
    return SpectrumSurface(
      face: part
          .face(
            SpectrumFace(
              fill: c.gray[25],
              line: part.isDisabled
                  ? c.line
                  : wrong
                  ? c.negative[900]
                  : here
                  ? c.heading
                  : c.line,
              lineWidth: 2,
              radius: part.corners.control,
            ),
          )
          .copyWith(focus: ring && here),
      child: SizedBox.fromSize(
        size: size,
        child: Center(
          child: slot.filled
              ? Text(
                  slot.obscured ? '•' : slot.character,
                  maxLines: 1,
                  style: part.text(
                    part.type.title.l.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    part.ink(c.body),
                  ),
                )
              : here
              ? SizedBox(
                  width: 1,
                  height: size.height * 0.42,
                  child: ColoredBox(color: c.body),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// Tells whether the field has the focus from the keyboard, as a text field
// does: a press in it draws no ring.
class _Ring extends StatefulWidget {
  const _Ring({required this.builder});

  final Widget Function(BuildContext context, bool ring) builder;

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> {
  late final RawFocusShown _ring;

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: _ring.onFocusChange,
    child: widget.builder(context, _ring.value),
  );
}
