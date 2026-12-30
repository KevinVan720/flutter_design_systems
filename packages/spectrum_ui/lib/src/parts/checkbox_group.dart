import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';

/// Check boxes under one name, with a line of help or what is wrong under them.
///
/// With a [selectAllLabel] a check box over them turns all on or off; a dash
/// says that some are.
///
/// ```dart
/// SpectrumCheckboxGroup<String>(
///   labelText: 'Send me',
///   options: const ['Comments', 'Reminders'],
///   labelOf: (option) => option,
///   value: chosen,
///   onChanged: (next) => setState(() => chosen = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const SpectrumCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.vertical,
    this.size,
    this.emphasized,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.style,
  });

  /// The choices.
  final List<T> options;

  /// The words of a choice.
  final String Function(T value) labelOf;

  /// What is on.
  final Set<T> value;

  /// Called with what is on after a press; null turns the group off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether a choice can be used; all can when null.
  final bool Function(T value)? isEnabled;

  /// Under each other, or in lines.
  final Axis direction;

  /// How large they are; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Whether what is on is in the accent; its form's when null.
  final bool? emphasized;

  /// The group's name.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether at least one has to be on.
  final bool required;

  /// The words of a checkbox over the others that turns all on or off.
  final String? selectAllLabel;

  /// Its check boxes' look over [SpectrumThemeData.checkboxStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final part = SpectrumPart(context, const [], const {}, size: own);
    final apart = part.height - part.line;
    return spectrumField(
      size: own,
      group: true,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      mergeSemantics: false,
      child: RawCheckboxGroup<T>(
        options: options,
        value: value,
        onChanged: onChanged,
        isEnabled: isEnabled,
        semanticLabel: labelText == null ? selectAllLabel : null,
        builder: (context, group) {
          final boxes = RawChipGroup(
            direction: direction,
            spacing: direction == Axis.vertical ? apart : 16,
            children: [
              for (final item in group.items)
                SpectrumCheckbox(
                  value: item.checked,
                  onChanged: item.onChanged,
                  isError: group.isError,
                  label: Text(labelOf(item.value)),
                  size: own,
                  emphasized: emphasized,
                  style: style,
                ),
            ],
          );
          final all = selectAllLabel;
          if (all == null) return boxes;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SpectrumCheckbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                isError: group.isError,
                label: Text(all),
                size: own,
                emphasized: emphasized,
                style: style,
              ),
              SizedBox(height: apart),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: part.box + part.boxGap,
                ),
                child: boxes,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
