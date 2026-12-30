import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A label, a help text and an error text for a control of your own.
/// [AuroraTextField] and [AuroraSelect] have theirs.
///
/// {@category Inputs}
class AuroraField extends StatelessWidget {
  /// A field around [child].
  const AuroraField({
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

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText]. An empty text only
  /// marks the control as an error.
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node of the control. A press on the label focuses it.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label, the control and the help text as
  /// one; null lets the control decide.
  final bool? mergeSemantics;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => auroraField(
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

/// The label and the texts of a field around [child]. Without [showsLabel] only
/// a screen reader reads the label.
Widget auroraField({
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
      _frame(AuroraTheme.of(context), parts, showsLabel),
  child: child,
);

Widget _frame(
  AuroraThemeData theme,
  RawInputDecoratorDetails parts,
  bool showsLabel,
) {
  final c = theme.colors;
  final label = showsLabel ? parts.label : null;
  final error = parts.errorText;
  final helper = parts.helperText;
  final quiet = theme.textTheme.secondary.copyWith(
    color: parts.enabled ? c.inkMuted : c.inkOff,
  );
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null) ...[
        auroraWords(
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
        const SizedBox(height: 7),
      ],
      parts.control,
      if (error != null) ...[
        const SizedBox(height: 7),
        ExcludeSemantics(
          child: auroraWords(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1.5),
                  child: AuroraIcon(AuroraIcons.error, size: 15),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(error)),
              ],
            ),
            style: quiet.copyWith(color: c.danger),
          ),
        ),
      ] else if (helper != null && !parts.isError) ...[
        const SizedBox(height: 7),
        ExcludeSemantics(child: auroraWords(Text(helper), style: quiet)),
      ],
    ],
  );
}
