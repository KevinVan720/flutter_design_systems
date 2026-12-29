import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'name_beside.dart';
import 'row_ground.dart';
import 'row_place.dart';

/// A control with its name over it in small grey words, and a line of help or
/// what is wrong under it.
///
/// [WeTextField] and [WeSelect] bring their own; use this round
/// anything else, such as a group of checkboxes. A control inside one with an
/// [errorText] shows itself as wrong.
///
/// {@category Inputs}
class WeField extends StatelessWidget {
  /// [child] with its words.
  const WeField({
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
  Widget build(BuildContext context) => weField(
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

/// [child] with a field's words. With [showsLabel] off the name is only heard;
/// with [inside] the control draws it on its own ground, with [weNamed]. Not
/// exported.
Widget weField({
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  bool inside = false,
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
      _frame(context, parts, showsLabel: showsLabel, inside: inside),
  child: child,
);

Widget _frame(
  BuildContext context,
  RawInputDecoratorDetails parts, {
  required bool showsLabel,
  required bool inside,
}) {
  final theme = WeTheme.of(context);
  final c = theme.colors;
  final name = showsLabel ? parts.label : null;
  final label = name == null
      ? null
      : parts.required
      ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: name),
            const ExcludeSemantics(child: Text(' *')),
          ],
        )
      : name;
  final error = parts.errorText;
  final helper = parts.helperText;
  final quiet = theme.textTheme.secondary.copyWith(
    color: parts.enabled ? c.inkMuted : c.inkFaint,
  );
  final note = error != null
      ? weWords(Text(error), style: quiet.copyWith(color: c.danger))
      : helper != null && !parts.isError
      ? weWords(Text(helper), style: quiet.copyWith(color: c.inkFaint))
      : null;
  final row = inside ? WeRowPlace.of(context) : null;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null && !inside)
        Padding(
          padding: const EdgeInsets.fromLTRB(weSide, 0, weSide, 3),
          child: weWords(label, style: quiet),
        ),
      if (inside)
        _FieldName(
          name: label,
          text: parts.labelText ?? '',
          isError: parts.isError,
          child: parts.control,
        )
      else
        parts.control,
      if (note != null) _under(row, ExcludeSemantics(child: note)),
    ],
  );
}

// [note] under a field, on the page: a group has no ground there. A long list's
// rows keep it on theirs.
Widget _under(WeRowPlace? row, Widget note) => switch (row) {
  null => Padding(
    padding: const EdgeInsets.fromLTRB(weSide, 8, weSide, 0),
    child: note,
  ),
  WeRowPlace(apart: true, :final last) => WeRowNote(
    child: Padding(
      padding: EdgeInsets.fromLTRB(weSide, 8, weSide, last ? 0 : 8),
      child: note,
    ),
  ),
  _ => Padding(
    padding: const EdgeInsets.fromLTRB(weSide, 0, weSide, weSide),
    child: note,
  ),
};

// Hands a field's name to the ground it stands on.
class _FieldName extends InheritedWidget {
  const _FieldName({
    required this.name,
    required this.text,
    required this.isError,
    required super.child,
  });

  final Widget? name;
  final String text;
  final bool isError;

  @override
  bool updateShouldNotify(_FieldName old) =>
      name != old.name || text != old.text || isError != old.isError;
}

/// Whether the name of the field round [context] stands over what is in it: with
/// [over], where the words are large, and where it needs more than two lines or
/// has a word longer than the column. Not exported.
bool weNameIsOver(BuildContext context, {bool over = false}) {
  final field = context.dependOnInheritedWidgetOfExactType<_FieldName>();
  return field?.name != null &&
      (over ||
          MediaQuery.textScalerOf(context).scale(17) > 21 ||
          !_fitsBeside(context, field!.text));
}

/// [child] with the name of its field before it, in a column as wide as every
/// other field's, or over it, [top] under the edge. [child] begins [lead] before
/// its words. With [whole] it stays on one line: where it has no room beside the
/// name it goes under it, [tuck] into its own room over the words. A [child] of
/// several rows, the first [firstRow] high, has the name beside that one. A name
/// on two lines beside it has the room [beside] over and under it, [top] when
/// that is null. Not exported.
Widget weNamed(
  BuildContext context, {
  bool over = false,
  double top = weSide,
  double? beside,
  double lead = 0,
  bool whole = false,
  double tuck = 0,
  double? firstRow,
  required Widget child,
}) {
  final field = context.dependOnInheritedWidgetOfExactType<_FieldName>();
  final name = field?.name;
  if (field == null || name == null) return child;
  final c = WeTheme.of(context).colors;
  final words = weWords(
    name,
    style: WeTheme.of(context).textTheme.body
        .copyWith(color: field.isError ? c.danger : c.ink),
  );
  return weNameIsOver(context, over: over)
      ? Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(start: lead, top: top),
              child: words,
            ),
            child,
          ],
        )
      : whole
      ? WeNameBeside(
          column: weNameWidth,
          lead: lead,
          top: top,
          beside: beside ?? top,
          tuck: tuck,
          name: words,
          value: child,
        )
      : Row(
          crossAxisAlignment: firstRow == null
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            SizedBox(width: lead),
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: weNameWidth - lead,
                maxWidth: weNameWidth - lead,
                minHeight: firstRow ?? 0,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                // A name on two lines keeps its room in the cell.
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: beside ?? top),
                  // Just up to the first word of [child].
                  child: OverflowBox(
                    maxWidth: weNameWidth - weNameGap,
                    alignment: AlignmentDirectional.centerStart,
                    fit: OverflowBoxFit.deferToChild,
                    child: words,
                  ),
                ),
              ),
            ),
            Expanded(child: child),
          ],
        );
}

/// How wide the column of the fields' names is, with the room after them:
/// WeUI's, five letters of its own script, 8 and 16. Not exported.
const double weNameWidth = 109;

// Whether [name] stands in that column on two lines at most, its words whole.
bool _fitsBeside(BuildContext context, String name) {
  if (name.length < 10) return true;
  final painter = TextPainter(
    text: TextSpan(text: name, style: WeTheme.of(context).textTheme.body),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: weNameWidth - weNameGap);
  final fits =
      painter.minIntrinsicWidth <= weNameWidth - weNameGap &&
      painter.computeLineMetrics().length <= 2;
  painter.dispose();
  return fits;
}
