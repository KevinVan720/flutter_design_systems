import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/choice_face.dart';
import '../../parts/field_frame.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';

/// A field for a number, with a minus and a plus button.
///
/// A typed number counts when the user presses Enter or leaves the field, and
/// is kept between [min] and [max]. Say the limits in [helperText].
///
/// ```dart
/// CivicNumberField(
///   labelText: 'How many visitor days do you need?',
///   helperText: 'From 1 to 30 days.',
///   value: days,
///   min: 1,
///   max: 30,
///   onChanged: (value) => setState(() => days = value),
/// )
/// ```
class CivicNumberField extends StatelessWidget {
  /// A field for a number.
  const CivicNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits,
    this.labelText,
    this.helperText,
    this.errorText,
    this.widthInCharacters = 5,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(step > 0);

  /// The number; null for none.
  final double? value;

  /// Called with the new number, or null when the field is emptied; null
  /// disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number; no limit when null.
  final double? min;

  /// The highest number; no limit when null.
  final double? max;

  /// How much a button or an arrow key changes the number.
  final double step;

  /// How many decimals a typed number keeps; as many as [step] has when null.
  final int? fractionDigits;

  /// The label.
  final String? labelText;

  /// The help text under the label, such as the limits.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// The width of the field, in digits.
  final int widthInCharacters;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// The style of the text field, over [CivicThemeData.textFieldStyle]. The
  /// buttons use [CivicThemeData.secondaryButtonStyle].
  ///
  /// Also uses `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final enabled = onChanged != null;
    final number = RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      fractionDigits: fractionDigits,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: labelText,
      // The input joins the field's node, which takes its value from it: the
      // number is heard once, with the field's name and its steps.
      fieldBuilder: (context, field) => CivicTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        onEditingComplete: field.onEditingComplete,
        widthInCharacters: widthInCharacters,
        isError: errorText != null || RawInputDecorator.isErrorOf(context),
        enabled: enabled,
        style: style,
      ),
      buttonBuilder: (context, button) => RawTapTargetPadding(
        minSize: civicTapTarget(
          context,
          RawStyleOf([style, t.textFieldStyle], const {}),
        ),
        child: SizedBox(
          width: t.controlHeight,
          child: CivicChoiceSurface(
            states: button.states,
            styles: [t.secondaryButtonStyle],
            padding: EdgeInsets.zero,
            child: CivicGlyph(
              button.isIncrement ? RawGlyph.add : RawGlyph.remove,
              size:
                  RawStyleOf([style, t.textFieldStyle], const {}).iconSize ??
                  24,
            ),
          ),
        ),
      ),
      layoutBuilder: (context, field, decrement, increment) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CivicSpacing.s8,
        children: [
          decrement,
          // The field as wide as its characters: the buttons stand beside it.
          Flexible(child: IntrinsicWidth(child: field)),
          increment,
        ],
      ),
    );
    final row = Align(
      alignment: AlignmentDirectional.centerStart,
      child: number,
    );
    // Without words, too: the input then leaves its node to the number's.
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      builder: (context, parts) => CivicFieldFrame(parts: parts),
      child: row,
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
      ..add(DoubleProperty('step', step, defaultValue: 1))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
