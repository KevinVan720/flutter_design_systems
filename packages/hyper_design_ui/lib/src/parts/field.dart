import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';

/// A control with its name over it, and a line of help or what is wrong under
/// it.
///
/// [HyperTextField] and [HyperSelect] bring their own; use this round
/// anything else, such as a group of checkboxes. A control inside one with an
/// [errorText] shows itself as wrong.
///
/// {@category Inputs}
class HyperField extends StatelessWidget {
  /// [child] with its words.
  const HyperField({
    super.key,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
    required this.child,
  });

  /// Its name.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText]; an empty string marks the
  /// control without words.
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The control's focus: a tap on the name gives it.
  final FocusNode? focusNode;

  /// Whether the name, the control and the help are read as one; decided by
  /// the control when null.
  final bool? mergeSemantics;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => hyperField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'));
  }
}

/// Marks under a group's [name], in one line with it; at the start when it has
/// none.
Widget hyperUnderName(String? name, Widget marks) => name == null
    ? marks
    : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: marks,
      );

/// [child] with a field's words, drawn as [layers] say.
Widget hyperField({
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  required Widget child,
}) => DefaultTextStyle.merge(
  // Its words begin at its edge on a dialog too, whose own stand in the middle.
  textAlign: TextAlign.start,
  child: RawInputDecorator(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText == '' ? null : errorText,
    isError: errorText == '',
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) =>
        _frame(HyperTheme.of(context), parts, showsLabel: showsLabel),
    child: child,
  ),
);

Widget _frame(
  HyperThemeData theme,
  RawInputDecoratorDetails parts, {
  required bool showsLabel,
}) {
  final c = theme.colors;
  final label = showsLabel ? parts.label : null;
  final error = parts.errorText;
  final helper = parts.helperText;
  final name = theme.textTheme.secondary.copyWith(
    color: parts.enabled ? c.inkMuted : c.inkOff,
  );
  final note = name.copyWith(fontSize: 13.4, height: 18 / 13.4);
  Widget under(String words, Color? color) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
    child: ExcludeSemantics(
      child: hyperWords(Text(words), style: note.copyWith(color: color)),
    ),
  );
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
          child: hyperWords(
            parts.required
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: label),
                      const ExcludeSemantics(child: Text(' *')),
                    ],
                  )
                : label,
            style: name,
          ),
        ),
      parts.control,
      if (error != null)
        under(error, c.danger)
      else if (helper != null && !parts.isError)
        under(helper, null),
    ],
  );
}
