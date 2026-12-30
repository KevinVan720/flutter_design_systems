import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawInputDecorator;

import '../../parts/option.dart';
import '../../theme.dart';

/// A checkbox with a label.
///
/// For several under one question, use a [CivicCheckboxGroup]. For a larger
/// box, give it a `CivicStyle.from(fixedSize: const Size.square(40))`.
///
/// ```dart
/// CivicCheckbox(
///   value: textMessages,
///   onChanged: (value) => setState(() => textMessages = value!),
///   labelText: 'Text message',
///   helperText: 'We will send a text when your permit is ready.',
/// )
/// ```
class CivicCheckbox extends StatelessWidget {
  /// A checkbox.
  const CivicCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.tristate = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(tristate || value != null);

  /// Whether it is checked; null is partly checked, with [tristate].
  final bool? value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// The label; without one, name it with a `Semantics` widget.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// Whether it can be partly checked too, with the value null.
  final bool tristate;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Its style, over [CivicThemeData.checkboxStyle].
  ///
  /// Doesn't use `iconSize` and `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return CivicOptionRow(
      styles: [style, context.civicTheme.checkboxStyle],
      mark: switch (value) {
        true => CivicMark.tick,
        false => CivicMark.none,
        null => CivicMark.dash,
      },
      round: false,
      checked: value,
      isError: RawInputDecorator.isErrorOf(context),
      labelText: labelText,
      helperText: helperText,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: change == null
          ? null
          : () => change(switch (value) {
              false => true,
              true => tristate ? null : false,
              null => false,
            }),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
