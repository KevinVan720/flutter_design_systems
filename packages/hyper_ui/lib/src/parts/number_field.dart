import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'well.dart';

/// A field for a number, with a button for one less and one for one more. The
/// arrow keys change it too, and Page Up and Page Down by more.
///
/// ```dart
/// HyperNumberField(
///   labelText: 'Copies',
///   value: copies,
///   min: 1,
///   max: 99,
///   onChanged: (next) => setState(() => copies = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperNumberField extends StatelessWidget {
  /// A field that holds [value].
  const HyperNumberField({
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

  /// Its text; its own when null.
  final TextEditingController? controller;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its name, over it.
  final String? labelText;

  /// Words in the empty field.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// What a screen reader says for a number, such as "3 copies".
  final String Function(double value)? semanticFormatterCallback;

  /// Its look over [HyperThemeData.textFieldStyle]: the levers, the
  /// face, the words, the corner and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final enabled = onChanged != null;
    final ownRoom = HyperPart(
      context,
      layers,
      const {},
    ).look.padding(Directionality.of(context));
    return hyperField(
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
        fieldBuilder: (context, field) => HyperEntry(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
          layers: layers,
          // The whole field is pressed to write in it.
          padding: ownRoom == null
              ? const EdgeInsetsDirectional.fromSTEB(16, 15, 0, 15)
              : EdgeInsets.zero,
        ),
        buttonBuilder: (context, button) => hyperFieldKey(
          context,
          HyperIcon(
            button.isIncrement ? HyperIcons.add : HyperIcons.remove,
            applyTextScaling: false,
          ),
          button.states,
        ),
        layoutBuilder: (context, field, less, more) => HyperWell(
          layers: layers,
          enabled: enabled,
          isError: errorText != null,
          padding: const EdgeInsetsDirectional.only(end: 11),
          child: Row(
            children: [
              Expanded(child: field),
              if (suffixText case final words?) ...[
                const SizedBox(width: 8),
                Text(
                  words,
                  style: theme.textTheme.body.copyWith(
                    color: enabled
                        ? theme.colors.inkMuted
                        : theme.colors.inkOff,
                  ),
                ),
              ],
              const SizedBox(width: 6),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
