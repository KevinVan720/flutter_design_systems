import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A control with its name over it, and a line of help or what is wrong under
/// it.
///
/// [NothingTextField] and [NothingSelect] bring their own; use this round
/// anything else, such as a group of checkboxes. A control inside one with an
/// [errorText] shows itself as wrong.
///
/// {@category Inputs}
class NothingField extends StatelessWidget {
  /// [child] with its words.
  const NothingField({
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
  Widget build(BuildContext context) => nothingField(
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

/// [child] with a field's words. With [showsLabel] off the name is only heard.
/// Not exported.
Widget nothingField({
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  required Widget child,
}) => RawInputDecorator(
  labelText: labelText,
  helperText: helperText,
  errorText: errorText == '' ? null : errorText,
  isError: errorText == '',
  required: required,
  enabled: enabled,
  focusNode: focusNode,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) =>
      _frame(NothingTheme.of(context), parts, showsLabel),
  child: child,
);

Widget _frame(
  NothingThemeData theme,
  RawInputDecoratorDetails parts,
  bool showsLabel,
) {
  final c = theme.colors;
  final label = showsLabel ? parts.label : null;
  final error = parts.errorText;
  final helper = parts.helperText;
  final quiet = theme.textTheme.secondary.copyWith(
    color: c.inkMuted.withValues(alpha: parts.enabled ? 1 : 0.38),
  );
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null) ...[
        nothingWords(
          parts.required
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: label),
                    const ExcludeSemantics(child: Text(' *')),
                  ],
                )
              : label,
          style: quiet,
        ),
        const SizedBox(height: 8),
      ],
      parts.control,
      if (error != null) ...[
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: nothingWords(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 0.5),
                  child: NothingIcon(NothingIcons.error, size: 18),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(error)),
              ],
            ),
            style: quiet.copyWith(color: c.dangerText),
          ),
        ),
      ] else if (helper != null && !parts.isError) ...[
        const SizedBox(height: 8),
        ExcludeSemantics(child: nothingWords(Text(helper), style: quiet)),
      ],
    ],
  );
}
