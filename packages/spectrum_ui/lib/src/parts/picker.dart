import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'menu.dart';
import 'opening.dart';

/// An option of a [SpectrumPicker].
///
/// {@category Inputs}
@immutable
class SpectrumPickerItem<T> {
  /// An option with [label] that stands for [value].
  const SpectrumPickerItem({
    required this.value,
    required this.label,
    this.description,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// A second line below the label, in the menu.
  final String? description;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;
}

/// A button that opens a list of options and shows the selected one.
///
/// For a long list, use a [SpectrumComboBox], where the user can type.
///
/// ```dart
/// SpectrumPicker<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       SpectrumPickerItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumPicker<T extends Object> extends StatelessWidget {
  /// A picker with [items].
  const SpectrumPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.quiet = false,
    this.size,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<SpectrumPickerItem<T>> items;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final String? labelText;

  /// Shown while nothing is selected.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it has no background and is only as wide as its text.
  final bool quiet;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.pickerStyle].
  ///
  /// A [quiet] picker doesn't use `side` and `shadows`.
  final SpectrumStyle? style;

  /// The style of the list, over [SpectrumThemeData.menuStyle].
  final SpectrumStyle? menuStyle;

  SpectrumPickerItem<T>? _item(T? option) {
    for (final item in items) {
      if (item.value == option) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final layers = [style, SpectrumTheme.of(context).pickerStyle];
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final columns = SpectrumMenuColumns(
      ticks: true,
      icons: items.any((item) => item.icon != null),
    );
    final part = SpectrumPart(context, layers, const {}, size: own);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText ?? semanticLabel,
      mouseCursor: SystemMouseCursors.basic,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      displayStringForOption: (option) => _item(option)?.label ?? '$option',
      isOptionEnabled: (option) => _item(option)?.enabled ?? false,
      presentation: RawSelectPopover<T>(
        motion: spectrumOpeningMotion,
        placement: RawPopoverPlacement(
          gap: switch (own) {
            SpectrumSize.xl => 9,
            SpectrumSize.l => 8,
            _ => 7,
          },
          margin: 12,
          matchAnchorWidth: !quiet,
        ),
        surfaceBuilder: (context, info, menu) {
          final list = menu.buildList(
            context,
            padding: const EdgeInsets.all(8),
          );
          return Transform.translate(
            // Its words stand under the picker's.
            offset: quiet
                ? Offset(
                    part.direction == TextDirection.ltr
                        ? -part.edge
                        : part.edge,
                    0,
                  )
                : Offset.zero,
            child: SpectrumFloating(
              info: info,
              layers: [menuStyle, SpectrumTheme.of(context).menuStyle],
              clip: true,
              child: quiet
                  ? ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: 192,
                        maxWidth: info.maxSize.width,
                        maxHeight: info.maxSize.height,
                      ),
                      child: IntrinsicWidth(child: list),
                    )
                  : list,
            ),
          );
        },
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        isError: wrong,
        mouseCursor: SpectrumPart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => spectrumPickerFace(
          context,
          SpectrumPart(context, layers, {
            // The menu shows that it was pressed.
            ...states.difference({if (field.isOpen) WidgetState.pressed}),
            if (field.isOpen) WidgetState.hovered,
          }, size: own),
          shown: field.label,
          icon: _item(field.value)?.icon,
          hintText: hintText,
          quiet: quiet,
        ),
      ),
      optionBuilder: (context, option, states) {
        final item = _item(option);
        return SpectrumMenuRow(
          label: Text(item?.label ?? '$option'),
          description: item?.description,
          leading: item?.icon,
          chosen: option == value,
          states: states,
          columns: columns,
          size: own,
          style: menuStyle,
        );
      },
    );
    return spectrumField(
      size: own,
      labelText: labelText ?? semanticLabel,
      showsLabel: labelText != null,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      fills: !quiet,
      child: quiet
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              widthFactor: 1,
              child: select,
            )
          : select,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The closed picker, with the selected option and an arrow.
Widget spectrumPickerFace(
  BuildContext context,
  SpectrumPart part, {
  required String? shown,
  Widget? icon,
  required String? hintText,
  required bool quiet,
}) {
  final c = part.colors;
  final wrong = part.isError && !part.isDisabled;
  final ink = part.ink(part.inkOwn);
  final sign = part.look.iconSize ?? part.line;
  final arrow = part.px(switch (part.size) {
    SpectrumSize.xl => 14,
    SpectrumSize.l => 12,
    _ => 10,
  });
  final words = RawCapCenter(
    child: Text(
      shown ?? hintText ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
  final body = Padding(
    padding: part.padding(
      EdgeInsets.symmetric(horizontal: quiet ? 0 : part.edge),
    ),
    child: SpectrumWords(
      style: part.text(part.words, ink),
      icon: part.iconInk(ink),
      iconSize: sign,
      child: Row(
        mainAxisSize: quiet ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (icon != null) ...[icon, SizedBox(width: part.gap)],
          if (quiet) Flexible(child: words) else Expanded(child: words),
          SizedBox(width: part.gap),
          if (wrong) ...[
            SpectrumIcon(
              SpectrumIcons.alertTriangle,
              size: part.line,
              color: c.negative[900],
            ),
            SizedBox(width: part.boxGap - part.iconInset * 3),
          ],
          RotatedBox(
            quarterTurns: 1,
            child: SpectrumMark(
              switch (part.size) {
                SpectrumSize.xs || SpectrumSize.s => SpectrumMarks.chevron75,
                SpectrumSize.m => SpectrumMarks.chevron100,
                SpectrumSize.l => SpectrumMarks.chevron200,
                SpectrumSize.xl => SpectrumMarks.chevron300,
              },
              width: arrow,
              color: part.iconInk(ink),
            ),
          ),
        ],
      ),
    ),
  );
  final Color fill;
  if (quiet) {
    fill = c.gray[100].withValues(alpha: 0);
  } else if (part.isDisabled) {
    fill = c.disabledFill;
  } else {
    fill = c.gray[part.isActive ? 200 : 100];
  }
  return SpectrumPressable(
    alignment: AlignmentDirectional.centerStart,
    child: part.surface(
      SpectrumFace(
        fill: fill,
        line: wrong && !quiet ? part.step(c.negative, 900) : null,
        lineWidth: 2,
        radius: part.radius,
      ),
      sinks: false,
      rim: !quiet,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? 0,
          minHeight: part.look.minimumSize?.height ?? part.heightOf(context),
        ),
        child: body,
      ),
    ),
  );
}
