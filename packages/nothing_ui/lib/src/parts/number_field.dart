import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';
import 'well.dart';

/// A field for a number, with a button for one less and one for one more. The
/// arrow keys change it too, and Page Up and Page Down by more.
///
/// ```dart
/// NothingNumberField(
///   labelText: 'Copies',
///   value: copies,
///   min: 1,
///   max: 99,
///   onChanged: (next) => setState(() => copies = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingNumberField extends StatelessWidget {
  /// A field that holds [value].
  const NothingNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.suffixText,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The number; null while the field is empty.
  final double? value;

  /// Called with the number as it changes; null turns the field off.
  final ValueChanged<double?>? onChanged;

  /// The least it can be.
  final double? min;

  /// The most it can be.
  final double? max;

  /// What a button and an arrow key add or take.
  final double step;

  /// What Page Up and Page Down add or take; ten steps when null.
  final double? pageStep;

  /// How many digits stand after the point; as many as [step] has when null.
  final int? fractionDigits;

  /// What it counts, after the number: km, hours.
  final String? suffixText;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// What a screen reader says for a number, such as "3 copies".
  final String Function(double value)? semanticFormatterCallback;

  /// Its look over [NothingThemeData.textFieldStyle]: the face,
  /// its edge, the words, the corner and the padding.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final enabled = onChanged != null;
    // Up to the buttons and as high as the box, so that a press anywhere in it
    // writes.
    final part = NothingPart(context, layers, const {});
    final line = theme.textTheme.body;
    final over = math.max(
      0.0,
      (nothingWellHeight(context, part) -
              MediaQuery.textScalerOf(context).scale(line.fontSize!) *
                  line.height!) /
          2,
    );
    final own =
        part.look.padding(part.direction) != null ||
        nothingIsLine(context, part);
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      child: RawNumberField(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        fractionDigits: fractionDigits,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        fieldBuilder: (context, field) => NothingEntry(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
          layers: layers,
          padding: own
              ? const EdgeInsetsDirectional.only(end: 6)
              : EdgeInsetsDirectional.fromSTEB(
                  part.isCompact ? 14 : 16,
                  over,
                  6,
                  over,
                ),
          suffix: suffixText == null
              ? null
              : Text(
                  suffixText!,
                  style: line.copyWith(
                    color: enabled
                        ? theme.colors.inkMuted
                        : theme.colors.inkOff,
                  ),
                ),
        ),
        buttonBuilder: (context, button) => nothingFieldKey(
          context,
          NothingIcon(
            button.isIncrement ? NothingIcons.add : NothingIcons.remove,
          ),
          button.states,
        ),
        layoutBuilder: (context, field, less, more) => NothingWell(
          layers: layers,
          enabled: enabled,
          isError: errorText != null,
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: Row(
            children: [
              Expanded(child: field),
              less,
              const SizedBox(width: 2),
              more,
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
