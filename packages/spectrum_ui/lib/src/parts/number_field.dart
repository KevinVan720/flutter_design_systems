import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';

/// A field for a number, with a minus and a plus at its end.
///
/// The arrow keys step it too, Page Up and Page Down by [pageStep], and the
/// keys can be held.
///
/// ```dart
/// SpectrumNumberField(
///   labelText: 'Hours',
///   value: hours,
///   min: 0,
///   step: 0.5,
///   onChanged: (value) => setState(() => hours = value ?? 0),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumNumberField extends StatelessWidget {
  /// A field at [value].
  const SpectrumNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.prefix,
    this.suffix,
    this.showsStepper = true,
    this.size,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number; empty when null.
  final double? value;

  /// Called with the number as it is taken, null for none; null turns the field
  /// off.
  final ValueChanged<double?>? onChanged;

  /// The least it takes.
  final double? min;

  /// The most it takes.
  final double? max;

  /// How much one press or an arrow key changes it.
  final double step;

  /// How much Page Up and Page Down change it; ten steps when null.
  final double? pageStep;

  /// How many digits stand after the point; as many as the [step] has when
  /// null.
  final int? fractionDigits;

  /// What stands before the number and is not part of it, such as a currency.
  final Widget? prefix;

  /// What stands after it: a unit.
  final Widget? suffix;

  /// Whether the minus and the plus show.
  final bool showsStepper;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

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

  /// What a screen reader says for a number: "12 hours".
  final String Function(double value)? semanticFormatterCallback;

  /// Its text; its own when null.
  final TextEditingController? controller;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// number, the corner and the least size.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).textFieldStyle];
    final enabled = onChanged != null;
    final part = SpectrumPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    }, size: own);
    final aside = part.words.copyWith(
      color: enabled ? part.colors.detail : part.colors.disabled,
    );
    Widget beside(Widget child) =>
        DefaultTextStyle.merge(style: aside, child: child);
    final (box: _, :gap, :end) = spectrumFieldKeys(part);
    return spectrumField(
      size: own,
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
        mouseCursor: SystemMouseCursors.basic,
        fieldBuilder: (context, field) => SpectrumEntry(
          layers: layers,
          size: own,
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
        ),
        buttonBuilder: (context, button) => SpectrumFieldKey(
          sign: SpectrumStepMark(isPlus: button.isIncrement, size: own),
          states: button.states,
          size: own,
        ),
        layoutBuilder: (context, field, less, more) => SpectrumFieldShell(
          layers: layers,
          size: own,
          enabled: enabled,
          isError: errorText != null,
          padding: EdgeInsetsDirectional.only(
            start: part.edge,
            end: showsStepper ? spectrumFieldKeysEnd(part) : part.edge,
          ),
          leading: prefix == null
              ? null
              : Padding(
                  padding: EdgeInsetsDirectional.only(end: part.gap),
                  child: beside(prefix!),
                ),
          trailing: suffix == null && !showsStepper
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (suffix case final unit?)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: part.gap,
                          end: showsStepper ? part.gap : 0,
                        ),
                        child: beside(unit),
                      ),
                    if (showsStepper) ...[
                      less,
                      SizedBox(width: math.max(0, gap - end * 2)),
                      more,
                    ],
                  ],
                ),
          child: field,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double?>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(IntProperty('fractionDigits', fractionDigits, defaultValue: null))
      ..add(
        FlagProperty(
          'showsStepper',
          value: showsStepper,
          ifTrue: 'showsStepper',
        ),
      )
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
