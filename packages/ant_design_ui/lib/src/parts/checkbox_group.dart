import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';

/// Check boxes under one name, with a line of help or what is wrong under them.
///
/// With a [selectAllLabel] a check box over them turns all on or off; a square
/// in it says that some are.
///
/// ```dart
/// AntCheckboxGroup<String>(
///   labelText: 'Send me',
///   options: const ['Comments', 'Reminders'],
///   labelOf: (option) => option,
///   value: chosen,
///   onChanged: (next) => setState(() => chosen = next),
/// )
/// ```
///
/// {@category Inputs}
class AntCheckboxGroup<T> extends StatelessWidget {
  /// A check box for each of [options].
  const AntCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.direction = Axis.horizontal,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.style,
  });

  /// The choices, in order.
  final List<T> options;

  /// Each choice's words.
  final String Function(T value) labelOf;

  /// What is on.
  final Set<T> value;

  /// Called with what is on after a press; null turns the group off.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether a choice can be made; all can when null.
  final bool Function(T value)? isEnabled;

  /// Along the page, or down it.
  final Axis direction;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether at least one has to be on.
  final bool required;

  /// The words of a check box over the others that turns all on or off.
  final String? selectAllLabel;

  /// Each check box's look over [AntThemeData.checkboxStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final all = selectAllLabel;
    return antField(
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
            spacing: part.isMobile
                ? (direction == Axis.vertical ? 8 : 16)
                : part.metrics.xs,
            children: [
              for (final item in group.items)
                AntCheckbox(
                  value: item.checked,
                  onChanged: item.onChanged,
                  isError: group.isError,
                  label: Text(labelOf(item.value)),
                  style: style,
                ),
            ],
          );
          if (all == null) return boxes;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: part.metrics.xs,
            children: [
              AntCheckbox(
                value: group.allChecked,
                tristate: true,
                onChanged: group.onAllChanged,
                isError: group.isError,
                label: Text(all),
                style: style,
              ),
              boxes,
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
      ..add(IterableProperty<T>('options', options))
      ..add(IterableProperty<T>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
