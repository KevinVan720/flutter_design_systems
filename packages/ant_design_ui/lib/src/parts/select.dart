import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';
import 'dropdown.dart';
import 'field.dart';
import 'opening.dart';
import 'picker.dart';

/// One choice of an [AntSelect].
///
/// {@category Inputs}
@immutable
class AntSelectOption<T> {
  /// The choice [value], shown as [label].
  const AntSelectOption({
    required this.value,
    required this.label,
    this.description,
    this.icon,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its words.
  final String label;

  /// A line under them in the list.
  final String? description;

  /// An icon before them.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that shows one of several choices and opens a list of them; on a
/// phone a row that brings up a wheel.
///
/// ```dart
/// AntSelect<Role>(
///   labelText: 'Role',
///   options: [
///     for (final role in Role.values)
///       AntSelectOption(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class AntSelect<T extends Object> extends StatelessWidget {
  /// The choices [options], at [value].
  const AntSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.prefix,
    this.size,
    this.variant,
    this.popupMatchesWidth = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.popupStyle,
  });

  /// The choices, in order.
  final List<AntSelectOption<T>> options;

  /// The one chosen; null for none yet.
  final T? value;

  /// Called with the choice made; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// What stands before the choice: an icon, a word.
  final Widget? prefix;

  /// How large it is; its form's size when null, and the middle one outside
  /// one.
  final AntSize? size;

  /// How its box looks; as its form says when null.
  final AntFieldVariant? variant;

  /// Whether the list is as wide as the field; as wide as its longest row
  /// otherwise.
  final bool popupMatchesWidth;

  /// What a screen reader calls it, where no [labelText] shows a name.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AntThemeData.selectStyle]: the box, its line, the words, the
  /// arrow, the corner, the padding and the least size.
  final AntStyle? style;

  /// The list's look over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  AntSelectOption<T>? _of(T? value) {
    for (final option in options) {
      if (option.value == value) return option;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final own = AntFormScope.sizeOf(context, size);
    final box = AntFormScope.variantOf(context, variant);
    final theme = AntTheme.of(context);
    final layers = antFieldLayers(style, theme.selectStyle, box);
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final icons = options.any((option) => option.icon != null);
    final name = labelText ?? semanticLabel;
    final select = RawSelect<T>(
      options: [for (final option in options) option.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: name,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      displayStringForOption: (option) => _of(option)?.label ?? '$option',
      isOptionEnabled: (option) => _of(option)?.enabled ?? false,
      presentation: theme.isMobile
          ? RawSelectRoute<T>(
              (context, menu) => _wheel(context, menu, name),
              useRootNavigator: true,
            )
          : RawSelectPopover<T>(
              motion: antPopoverMotion,
              placement: RawPopoverPlacement(
                gap: 4,
                margin: 8,
                matchAnchorWidth: popupMatchesWidth,
              ),
              surfaceBuilder: (context, info, menu) {
                final list = menu.buildList(
                  context,
                  padding: const EdgeInsets.all(4),
                );
                return AntFloating(
                  info: info,
                  layers: [popupStyle, AntTheme.of(context).dropdownStyle],
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: popupMatchesWidth ? 0 : info.anchorRect.width,
                      maxWidth: info.maxSize.width,
                      maxHeight: info.maxSize.height.clamp(0, 256 + 8),
                    ),
                    child: popupMatchesWidth
                        ? list
                        : IntrinsicWidth(child: list),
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
        mouseCursor: AntPart.cursor(layers, enabled: onChanged != null),
        onStatesChanged: (states) => AntFieldGround.press(
          context,
          held: states.contains(WidgetState.pressed),
        ),
        builder: (context, states, _) => _face(
          AntPart(context, layers, {
            ...states.difference({
              if (field.isOpen) ...{WidgetState.pressed, WidgetState.focused},
            }),
          }, size: own),
          variant: box,
          chosen: _of(field.value),
          isOpen: field.isOpen,
        ),
      ),
      optionBuilder: (context, value, states) {
        final option = _of(value);
        return AntRow(
          label: Text(option?.label ?? '$value'),
          description: option?.description,
          leading: option?.icon,
          chosen: value == this.value,
          strongWhenChosen: true,
          states: antOptionStates(states),
          icons: icons,
          style: popupStyle,
        );
      },
    );
    return antField(
      size: own,
      labelText: name,
      showsLabel: labelText != null,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      arrow: true,
      child: select,
    );
  }

  Route<Object?> _wheel(
    BuildContext context,
    RawSelectMenu<T> menu,
    String? name,
  ) {
    final at = options.indexWhere((option) => option.value == value);
    final column = AntPickerColumn(
      semanticLabel: name,
      itemCount: options.length,
      itemLabel: (i) => options[i].label,
      isItemEnabled: (i) => options[i].enabled,
    );
    return antPickerRoute(
      context,
      columnsAt: (_) => [column],
      selection: [at < 0 ? column.firstEnabled ?? 0 : at],
      title: labelText == null ? null : Text(labelText!),
      semanticLabel: menu.semanticLabel,
      onConfirm: (rows) => menu.choose(options[rows.first].value),
    );
  }

  Widget _face(
    AntPart part, {
    required AntFieldVariant variant,
    required AntSelectOption<T>? chosen,
    required bool isOpen,
  }) {
    final c = part.colors;
    final phone = part.isMobile;
    final words = phone ? part.type.large : part.words;
    final Color ink;
    if (chosen == null) {
      ink = c.textQuaternary;
    } else if (part.isDisabled && !phone) {
      ink = c.textQuaternary;
    } else {
      // The choice fades while the list shows it.
      ink = part.ink(isOpen && !phone ? c.textQuaternary : c.text);
    }
    final shown = Text(
      chosen?.label ?? hintText ?? '',
      // A phone's row grows with it.
      maxLines: phone ? null : 1,
      overflow: phone ? null : TextOverflow.ellipsis,
    );
    final before = prefix;
    final icon = chosen?.icon;
    final row = AntWords(
      style: part.text(words, ink),
      icon: part.iconInk(ink),
      iconSize: part.look.iconSize ?? words.fontSize,
      child: Row(
        children: [
          if (before != null) ...[
            DefaultTextStyle.merge(
              style: TextStyle(color: antAside(part)),
              child: before,
            ),
            const SizedBox(width: 4),
          ],
          if (icon != null) ...[icon, SizedBox(width: part.metrics.xs)],
          Expanded(child: shown),
          if (!phone) ...[
            SizedBox(width: part.metrics.xs),
            AntIcon(
              AntIcons.downOutlined,
              size: part.type.small.fontSize,
              color: part.iconInk(c.textQuaternary),
            ),
          ],
        ],
      ),
    );
    if (phone) {
      return antPale(
        part,
        part.surface(
          AntFace(
            fill: c.container.withValues(alpha: 0),
            radius: part.corners.sm,
            focusGap: 3,
          ),
          child: Padding(padding: part.padding(EdgeInsets.zero), child: row),
        ),
      );
    }
    final active = isOpen || part.isFocused;
    final line = words.fontSize! * words.height!;
    final least = part.look.minimumSize;
    return antUnderline(
      part,
      variant: variant,
      active: active,
      child: AntSurface(
        face: AntJoint.faceOf(
          part,
          antFieldFace(part, variant: variant, active: active),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? part.height,
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(
                horizontal: antFieldEdge(part, variant),
                vertical: (part.height - line).clamp(0, 99) / 2,
              ),
            ),
            child: row,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('options', options.length))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
