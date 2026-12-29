import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'field.dart';
import 'well.dart';

/// A field for a number, with a button for one less and one for one more. The
/// arrow keys change it too, and Page Up and Page Down by more.
///
/// ```dart
/// BacklitNumberField(
///   labelText: 'Copies',
///   value: copies,
///   min: 1,
///   max: 99,
///   onChanged: (next) => setState(() => copies = next),
/// )
/// ```
///
/// {@category Inputs}
class BacklitNumberField extends StatelessWidget {
  /// A field that holds [value].
  const BacklitNumberField({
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

  /// Its look over [BacklitThemeData.textFieldStyle]: the light under the
  /// caret, the face, the words, the corner and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final enabled = onChanged != null;
    // The number's node, for a tap on the box round it.
    FocusNode? line;
    return backlitField(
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
        fieldBuilder: (context, field) {
          line = field.focusNode;
          return BacklitEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            keyboardType: field.keyboardType,
            inputFormatters: field.inputFormatters,
            onEditingComplete: field.onEditingComplete,
            hintText: hintText,
            enabled: enabled,
            layers: layers,
          );
        },
        buttonBuilder: (context, button) => backlitFieldKey(
          context,
          BacklitIcon(
            button.isIncrement ? BacklitIcons.add : BacklitIcons.remove,
            applyTextScaling: false,
          ),
          button.states,
        ),
        layoutBuilder: (context, field, less, more) => MouseRegion(
          cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
          // A tap beside, over or under the number is the number's.
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? () => line?.requestFocus() : null,
            child: BacklitWell(
              layers: layers,
              enabled: enabled,
              isError: errorText != null,
              padding: const EdgeInsetsDirectional.fromSTEB(16, 5, 6, 5),
              child: Row(
                children: [
                  Expanded(child: field),
                  if (suffixText case final words?) ...[
                    const SizedBox(width: 6),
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
                  const SizedBox(width: 4),
                  more,
                ],
              ),
            ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
