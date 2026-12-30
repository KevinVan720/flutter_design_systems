import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';

/// A question with several checkboxes.
///
/// With [selectAllLabel], a checkbox above them checks all of them.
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
  /// A group with a checkbox for each of [options].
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

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The checked options.
  final Set<T> value;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be selected; all can when null.
  final bool Function(T value)? isEnabled;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// Whether it has the accent colour while it is on, instead of black; when
  /// null, as in its form.
  final bool? emphasized;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether at least one must be checked. The label then has a mark.
  final bool required;

  /// The label of a checkbox above the options that checks all of them; null
  /// shows none.
  final String? selectAllLabel;

  /// The style of the checkboxes, over [SpectrumThemeData.checkboxStyle].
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
