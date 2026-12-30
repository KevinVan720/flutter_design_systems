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

/// A text field for a number, with buttons for less and more.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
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
  /// A field for [value].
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
    this.showStepper = true,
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

  /// The number; null for an empty field.
  final double? value;

  /// Called with the new number, and with null when the field is emptied; null
  /// disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number.
  final double? min;

  /// The highest number.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// How much Page Up and Page Down change it; ten times [step] when null.
  final double? pageStep;

  /// How many decimals it shows; as many as [step] has when null.
  final int? fractionDigits;

  /// Something before the number, such as a currency.
  final Widget? prefix;

  /// Something after the number, such as a unit.
  final Widget? suffix;

  /// Whether it has the buttons for less and more.
  final bool showStepper;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Writes the number for a screen reader, such as "12 hours".
  final String Function(double value)? semanticFormatterCallback;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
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
          leading: Padding(
            padding: EdgeInsetsDirectional.only(
              start: part.edge,
              end: prefix == null ? 0 : part.gap,
            ),
            child: prefix == null ? null : beside(prefix!),
          ),
          trailing: suffix == null
              ? null
              : Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: part.gap,
                    end: showStepper ? part.gap : 0,
                  ),
                  child: beside(suffix!),
                ),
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
            end: showStepper ? spectrumFieldKeysEnd(part) : part.edge,
          ),
          trailing: !showStepper
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    less,
                    SizedBox(width: math.max(0, gap - end * 2)),
                    more,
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
        FlagProperty('showStepper', value: showStepper, ifTrue: 'showStepper'),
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
