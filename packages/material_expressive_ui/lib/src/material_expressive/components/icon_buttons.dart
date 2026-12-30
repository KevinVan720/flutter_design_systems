/// Icon buttons, and icon buttons that are on or off.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../color.dart';
import '../component_themes.dart';
import '../icons.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/filled_icon_button_tokens.g.dart';
import '../internal/tokens/filled_tonal_icon_button_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/large_icon_button_tokens.g.dart';
import '../internal/tokens/medium_icon_button_tokens.g.dart';
import '../internal/tokens/outlined_icon_button_tokens.g.dart';
import '../internal/tokens/small_icon_button_tokens.g.dart';
import '../internal/tokens/standard_icon_button_tokens.g.dart';
import '../internal/tokens/x_large_icon_button_tokens.g.dart';
import '../internal/tokens/x_small_icon_button_tokens.g.dart';
import '../parts/squeeze_limit.dart';
import '../parts/width_probe.dart';
import '../states.dart';
import '../parts/styled_content.dart';
import '../theme.dart';
import 'buttons.dart' show ExpressiveButtonGroup;
import '../parts/child_widgets.dart';

/// The kinds of icon buttons.
enum ExpressiveIconButtonKind {
  /// No background, for the least important actions.
  standard,

  /// In the main colour, for the most important action.
  filled,

  /// In a light secondary colour.
  filledTonal,

  /// With a border.
  outlined,
}

/// The heights of an icon button.
enum ExpressiveIconButtonSize {
  /// 32, with an icon of 20.
  extraSmall,

  /// 40, with an icon of 24: the usual size.
  small,

  /// 56, with an icon of 24.
  medium,

  /// 96, with an icon of 32.
  large,

  /// 136, with an icon of 40.
  extraLarge,
}

/// How wide an icon button is for its height.
enum ExpressiveIconButtonWidth {
  /// Narrower than high.
  narrow,

  /// As wide as high.
  uniform,

  /// Wider than high.
  wide,
}

/// The corners of an icon button.
enum ExpressiveIconButtonShape {
  /// Round.
  round,

  /// Less rounded corners.
  square,
}

/// The sizes in a button of one height.
@immutable
class _IconMetrics {
  const _IconMetrics({
    required this.height,
    required this.iconSize,
    required this.narrowSpace,
    required this.uniformSpace,
    required this.wideSpace,
    required this.round,
    required this.square,
    required this.pressed,
    required this.selectedRound,
    required this.selectedSquare,
  });

  static _IconMetrics of(ExpressiveIconButtonSize size) => switch (size) {
    ExpressiveIconButtonSize.extraSmall => _xs,
    ExpressiveIconButtonSize.small => _s,
    ExpressiveIconButtonSize.medium => _m,
    ExpressiveIconButtonSize.large => _l,
    ExpressiveIconButtonSize.extraLarge => _xl,
  };

  // `IconButtonWidthOption.Uniform` adds the default leading space twice, as
  // Compose does.
  static const _IconMetrics _xs = _IconMetrics(
    height: ExpressiveXSmallIconButtonTokens.containerHeight,
    iconSize: ExpressiveXSmallIconButtonTokens.iconSize,
    narrowSpace:
        ExpressiveXSmallIconButtonTokens.narrowLeadingSpace +
        ExpressiveXSmallIconButtonTokens.narrowTrailingSpace,
    uniformSpace:
        ExpressiveXSmallIconButtonTokens.defaultLeadingSpace +
        ExpressiveXSmallIconButtonTokens.defaultLeadingSpace,
    wideSpace:
        ExpressiveXSmallIconButtonTokens.wideLeadingSpace +
        ExpressiveXSmallIconButtonTokens.wideTrailingSpace,
    round: ExpressiveXSmallIconButtonTokens.containerShapeRound,
    square: ExpressiveXSmallIconButtonTokens.containerShapeSquare,
    pressed: ExpressiveXSmallIconButtonTokens.pressedContainerShape,
    selectedRound: ExpressiveXSmallIconButtonTokens.selectedContainerShapeRound,
    selectedSquare:
        ExpressiveXSmallIconButtonTokens.selectedContainerShapeSquare,
  );

  static const _IconMetrics _s = _IconMetrics(
    height: ExpressiveSmallIconButtonTokens.containerHeight,
    iconSize: ExpressiveSmallIconButtonTokens.iconSize,
    narrowSpace:
        ExpressiveSmallIconButtonTokens.narrowLeadingSpace +
        ExpressiveSmallIconButtonTokens.narrowTrailingSpace,
    uniformSpace:
        ExpressiveSmallIconButtonTokens.defaultLeadingSpace +
        ExpressiveSmallIconButtonTokens.defaultLeadingSpace,
    wideSpace:
        ExpressiveSmallIconButtonTokens.wideLeadingSpace +
        ExpressiveSmallIconButtonTokens.wideTrailingSpace,
    round: ExpressiveSmallIconButtonTokens.containerShapeRound,
    square: ExpressiveSmallIconButtonTokens.containerShapeSquare,
    pressed: ExpressiveSmallIconButtonTokens.pressedContainerShape,
    selectedRound: ExpressiveSmallIconButtonTokens.selectedContainerShapeRound,
    selectedSquare:
        ExpressiveSmallIconButtonTokens.selectedContainerShapeSquare,
  );

  static const _IconMetrics _m = _IconMetrics(
    height: ExpressiveMediumIconButtonTokens.containerHeight,
    iconSize: ExpressiveMediumIconButtonTokens.iconSize,
    narrowSpace:
        ExpressiveMediumIconButtonTokens.narrowLeadingSpace +
        ExpressiveMediumIconButtonTokens.narrowTrailingSpace,
    uniformSpace:
        ExpressiveMediumIconButtonTokens.defaultLeadingSpace +
        ExpressiveMediumIconButtonTokens.defaultLeadingSpace,
    wideSpace:
        ExpressiveMediumIconButtonTokens.wideLeadingSpace +
        ExpressiveMediumIconButtonTokens.wideTrailingSpace,
    round: ExpressiveMediumIconButtonTokens.containerShapeRound,
    square: ExpressiveMediumIconButtonTokens.containerShapeSquare,
    pressed: ExpressiveMediumIconButtonTokens.pressedContainerShape,
    selectedRound: ExpressiveMediumIconButtonTokens.selectedContainerShapeRound,
    selectedSquare:
        ExpressiveMediumIconButtonTokens.selectedContainerShapeSquare,
  );

  // The large size names its default space `uniform`.
  static const _IconMetrics _l = _IconMetrics(
    height: ExpressiveLargeIconButtonTokens.containerHeight,
    iconSize: ExpressiveLargeIconButtonTokens.iconSize,
    narrowSpace:
        ExpressiveLargeIconButtonTokens.narrowLeadingSpace +
        ExpressiveLargeIconButtonTokens.narrowTrailingSpace,
    uniformSpace:
        ExpressiveLargeIconButtonTokens.uniformLeadingSpace +
        ExpressiveLargeIconButtonTokens.uniformLeadingSpace,
    wideSpace:
        ExpressiveLargeIconButtonTokens.wideLeadingSpace +
        ExpressiveLargeIconButtonTokens.wideTrailingSpace,
    round: ExpressiveLargeIconButtonTokens.containerShapeRound,
    square: ExpressiveLargeIconButtonTokens.containerShapeSquare,
    pressed: ExpressiveLargeIconButtonTokens.pressedContainerShape,
    selectedRound: ExpressiveLargeIconButtonTokens.selectedContainerShapeRound,
    selectedSquare:
        ExpressiveLargeIconButtonTokens.selectedContainerShapeSquare,
  );

  static const _IconMetrics _xl = _IconMetrics(
    height: ExpressiveXLargeIconButtonTokens.containerHeight,
    iconSize: ExpressiveXLargeIconButtonTokens.iconSize,
    narrowSpace:
        ExpressiveXLargeIconButtonTokens.narrowLeadingSpace +
        ExpressiveXLargeIconButtonTokens.narrowTrailingSpace,
    uniformSpace:
        ExpressiveXLargeIconButtonTokens.defaultLeadingSpace +
        ExpressiveXLargeIconButtonTokens.defaultLeadingSpace,
    wideSpace:
        ExpressiveXLargeIconButtonTokens.wideLeadingSpace +
        ExpressiveXLargeIconButtonTokens.wideTrailingSpace,
    round: ExpressiveXLargeIconButtonTokens.containerShapeRound,
    square: ExpressiveXLargeIconButtonTokens.containerShapeSquare,
    pressed: ExpressiveXLargeIconButtonTokens.pressedContainerShape,
    selectedRound: ExpressiveXLargeIconButtonTokens.selectedContainerShapeRound,
    selectedSquare:
        ExpressiveXLargeIconButtonTokens.selectedContainerShapeSquare,
  );

  final double height;
  final double iconSize;
  final double narrowSpace;
  final double uniformSpace;
  final double wideSpace;
  final ExpressiveShapeKey round;
  final ExpressiveShapeKey square;
  final ExpressiveShapeKey pressed;
  final ExpressiveShapeKey selectedRound;
  final ExpressiveShapeKey selectedSquare;

  /// The size of the button at this width.
  Size container(ExpressiveIconButtonWidth width) => Size(
    iconSize +
        switch (width) {
          ExpressiveIconButtonWidth.narrow => narrowSpace,
          ExpressiveIconButtonWidth.uniform => uniformSpace,
          ExpressiveIconButtonWidth.wide => wideSpace,
        },
    height,
  );
}

/// The colours and the border of a button in one state.
@immutable
class _IconPaint {
  const _IconPaint(this.container, this.content, [this.side = BorderSide.none]);

  final Color container;
  final Color content;
  final BorderSide side;

  /// These with the style from the [theme].
  _IconPaint themed(
    ExpressiveComponentThemeData theme,
    Set<WidgetState> states,
  ) {
    if (theme.isEmpty) return this;
    return _IconPaint(
      ExpressiveComponentThemeData.resolve(
        theme.backgroundColor,
        states,
        container,
      ),
      ExpressiveComponentThemeData.resolve(
        theme.foregroundColor,
        states,
        content,
      ),
      side.style == BorderStyle.none || side.width <= 0
          ? side
          : side.copyWith(
              color: ExpressiveComponentThemeData.resolve(
                theme.outline,
                states,
                side.color,
              ),
            ),
    );
  }
}

const Color _transparent = expressiveTransparent;

Color _alpha(
  ExpressiveColorScheme colors,
  ExpressiveColorRole role,
  double alpha,
) => colors.role(role).withValues(alpha: alpha);

/// The border of an outlined button.
BorderSide _outline(
  ExpressiveColorScheme colors,
  Color ambient, {
  required bool vibrant,
  required bool enabled,
}) {
  final color = vibrant
      ? colors.role(ExpressiveOutlinedIconButtonTokens.outlineColor)
      : ambient;
  return BorderSide(
    width: ExpressiveSmallIconButtonTokens.outlinedOutlineWidth,
    color: enabled
        ? color
        : color.withValues(
            alpha: ExpressiveOutlinedIconButtonTokens.disabledOpacity,
          ),
  );
}

/// The colours and the border of a button.
_IconPaint _iconPaint(
  ExpressiveColorScheme colors,
  ExpressiveIconButtonKind kind, {
  required Color ambient,
  required bool vibrant,
  required bool enabled,
  required bool toggle,
  required bool checked,
}) {
  switch (kind) {
    case ExpressiveIconButtonKind.standard:
      if (!enabled) {
        return _IconPaint(
          _transparent,
          (vibrant
                  ? colors.role(
                      ExpressiveStandardIconButtonTokens.disabledColor,
                    )
                  : ambient)
              .withValues(
                alpha: ExpressiveStandardIconButtonTokens.disabledOpacity,
              ),
        );
      }
      if (toggle && checked) {
        return _IconPaint(
          _transparent,
          colors.role(ExpressiveStandardIconButtonTokens.selectedColor),
        );
      }
      return _IconPaint(
        _transparent,
        vibrant
            ? colors.role(
                toggle
                    ? ExpressiveStandardIconButtonTokens.unselectedColor
                    : ExpressiveStandardIconButtonTokens.color,
              )
            : ambient,
      );
    case ExpressiveIconButtonKind.filled:
      if (!enabled) {
        return _IconPaint(
          _alpha(
            colors,
            ExpressiveFilledIconButtonTokens.disabledContainerColor,
            ExpressiveFilledIconButtonTokens.disabledContainerOpacity,
          ),
          _alpha(
            colors,
            ExpressiveFilledIconButtonTokens.disabledColor,
            ExpressiveFilledIconButtonTokens.disabledOpacity,
          ),
        );
      }
      if (!toggle) {
        return _IconPaint(
          colors.role(ExpressiveFilledIconButtonTokens.containerColor),
          colors.role(ExpressiveFilledIconButtonTokens.color),
        );
      }
      return checked
          ? _IconPaint(
              colors.role(
                ExpressiveFilledIconButtonTokens.selectedContainerColor,
              ),
              colors.role(ExpressiveFilledIconButtonTokens.selectedColor),
            )
          : _IconPaint(
              colors.role(
                ExpressiveFilledIconButtonTokens.unselectedContainerColor,
              ),
              colors.role(ExpressiveFilledIconButtonTokens.unselectedColor),
            );
    case ExpressiveIconButtonKind.filledTonal:
      if (!enabled) {
        return _IconPaint(
          _alpha(
            colors,
            ExpressiveFilledTonalIconButtonTokens.disabledContainerColor,
            ExpressiveFilledTonalIconButtonTokens.disabledContainerOpacity,
          ),
          _alpha(
            colors,
            ExpressiveFilledTonalIconButtonTokens.disabledColor,
            ExpressiveFilledTonalIconButtonTokens.disabledOpacity,
          ),
        );
      }
      if (!toggle) {
        return _IconPaint(
          colors.role(ExpressiveFilledTonalIconButtonTokens.containerColor),
          colors.role(ExpressiveFilledTonalIconButtonTokens.color),
        );
      }
      return checked
          ? _IconPaint(
              colors.role(
                ExpressiveFilledTonalIconButtonTokens.selectedContainerColor,
              ),
              colors.role(ExpressiveFilledTonalIconButtonTokens.selectedColor),
            )
          : _IconPaint(
              colors.role(
                ExpressiveFilledTonalIconButtonTokens.unselectedContainerColor,
              ),
              colors.role(
                ExpressiveFilledTonalIconButtonTokens.unselectedColor,
              ),
            );
    case ExpressiveIconButtonKind.outlined:
      // A checked outlined toggle draws no border
      // (`outlinedIconToggleButtonBorder`), enabled or not.
      final side = toggle && checked
          ? BorderSide.none
          : _outline(colors, ambient, vibrant: vibrant, enabled: enabled);
      if (!enabled) {
        return _IconPaint(
          _transparent,
          (vibrant
                  ? colors.role(
                      ExpressiveOutlinedIconButtonTokens.disabledColor,
                    )
                  : ambient)
              .withValues(
                alpha: ExpressiveOutlinedIconButtonTokens.disabledOpacity,
              ),
          side,
        );
      }
      if (toggle && checked) {
        final container = colors.role(
          ExpressiveOutlinedIconButtonTokens.selectedContainerColor,
        );
        return _IconPaint(
          container,
          vibrant
              ? colors.role(ExpressiveOutlinedIconButtonTokens.selectedColor)
              : colors.contentColorFor(container) ?? ambient,
        );
      }
      return _IconPaint(
        _transparent,
        vibrant
            ? colors.role(
                toggle
                    ? ExpressiveOutlinedIconButtonTokens.unselectedColor
                    : ExpressiveOutlinedIconButtonTokens.color,
              )
            : ambient,
        side,
      );
  }
}

/// The colour for icons at this place.
Color _ambient(BuildContext context, ExpressiveColorScheme colors) =>
    IconTheme.of(context).color ?? colors.onSurfaceVariant;

/// A button with an icon.
///
/// Give it a [semanticLabel] or a [tooltip], since an icon has no text. It is
/// disabled when [onPressed] and [onLongPress] are both null.
class ExpressiveIconButton extends StatelessWidget {
  /// A button without a background.
  const ExpressiveIconButton(
    this.icon, {
    required this.onPressed,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.vibrant = false,
    this.semanticLabel,
    this.tooltip,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.standard;

  /// A button in the main colour.
  const ExpressiveIconButton.filled(
    this.icon, {
    required this.onPressed,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.semanticLabel,
    this.tooltip,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.filled,
       vibrant = false;

  /// A button in a light secondary colour.
  const ExpressiveIconButton.filledTonal(
    this.icon, {
    required this.onPressed,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.semanticLabel,
    this.tooltip,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.filledTonal,
       vibrant = false;

  /// A button with a border.
  const ExpressiveIconButton.outlined(
    this.icon, {
    required this.onPressed,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.vibrant = false,
    this.semanticLabel,
    this.tooltip,
    this.onLongPress,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.outlined;

  /// The icon, such as an [Icon] with one of [ExpressiveSymbols].
  final Widget icon;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The kind.
  final ExpressiveIconButtonKind kind;

  /// Its style, over [ExpressiveThemeData.iconButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The size.
  final ExpressiveIconButtonSize size;

  /// How wide it is for its height.
  final ExpressiveIconButtonWidth width;

  /// The corners.
  final ExpressiveIconButtonShape shape;

  /// Whether the icon has the theme's colour for icons, and not the colour
  /// around it. It counts for a standard and an outlined button.
  final bool vibrant;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text of its tooltip. A screen reader takes it as the name when there
  /// is no [semanticLabel].
  final String? tooltip;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The size at which a button is drawn, without its larger tap target.
  static Size containerSize(
    ExpressiveIconButtonSize size, [
    ExpressiveIconButtonWidth width = ExpressiveIconButtonWidth.uniform,
  ]) => _IconMetrics.of(size).container(width);

  /// The size of the icon in a button of [size].
  static double iconSizeOf(ExpressiveIconButtonSize size) =>
      _IconMetrics.of(size).iconSize;

  @override
  Widget build(BuildContext context) => _IconButtonBody(
    icon: icon,
    kind: kind,
    style: style,
    size: size,
    width: width,
    shape: shape,
    vibrant: vibrant,
    toggle: false,
    checked: false,
    onTap: onPressed,
    onLongPress: onLongPress,
    semanticLabel: semanticLabel,
    tooltip: tooltip,
    focusNode: focusNode,
    autofocus: autofocus,
    debugName: 'ExpressiveIconButton',
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(EnumProperty<ExpressiveIconButtonKind>('kind', kind))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveIconButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveIconButtonSize.small,
        ),
      )
      ..add(
        EnumProperty<ExpressiveIconButtonWidth>(
          'width',
          width,
          defaultValue: ExpressiveIconButtonWidth.uniform,
        ),
      )
      ..add(
        EnumProperty<ExpressiveIconButtonShape>(
          'shape',
          shape,
          defaultValue: ExpressiveIconButtonShape.round,
        ),
      )
      ..add(FlagProperty('vibrant', value: vibrant, ifTrue: 'vibrant'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('tooltip', tooltip, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// An icon button that is on or off. Its shape changes with it, and its icon is
/// filled while on.
///
/// Give it a [semanticLabel] or a [tooltip].
class ExpressiveIconToggleButton extends StatelessWidget {
  /// A toggle button without a background.
  const ExpressiveIconToggleButton(
    this.icon, {
    required this.value,
    required this.onChanged,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.vibrant = true,
    this.semanticLabel,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.standard;

  /// A toggle button in the main colour while on.
  const ExpressiveIconToggleButton.filled(
    this.icon, {
    required this.value,
    required this.onChanged,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.vibrant = true,
    this.semanticLabel,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.filled;

  /// A toggle button in the secondary colour while on.
  const ExpressiveIconToggleButton.filledTonal(
    this.icon, {
    required this.value,
    required this.onChanged,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.vibrant = true,
    this.semanticLabel,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.filledTonal;

  /// A toggle button with a border.
  const ExpressiveIconToggleButton.outlined(
    this.icon, {
    required this.value,
    required this.onChanged,
    this.style,
    this.size = ExpressiveIconButtonSize.small,
    this.width = ExpressiveIconButtonWidth.uniform,
    this.shape = ExpressiveIconButtonShape.round,
    this.vibrant = true,
    this.semanticLabel,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : kind = ExpressiveIconButtonKind.outlined;

  /// The icon, such as an [Icon] with one of [ExpressiveSymbols].
  final Widget icon;

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The kind.
  final ExpressiveIconButtonKind kind;

  /// Its style, over [ExpressiveThemeData.iconButtonTheme].
  ///
  /// Also uses `mouseCursor` and `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The size.
  final ExpressiveIconButtonSize size;

  /// How wide it is for its height.
  final ExpressiveIconButtonWidth width;

  /// The corners while off.
  final ExpressiveIconButtonShape shape;

  /// Whether the icon has the theme's colour for icons, and not the colour
  /// around it. It counts for a standard and an outlined button.
  final bool vibrant;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The text of its tooltip. A screen reader takes it as the name when there
  /// is no [semanticLabel].
  final String? tooltip;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return _IconButtonBody(
      icon: icon,
      kind: kind,
      style: style,
      size: size,
      width: width,
      shape: shape,
      vibrant: vibrant,
      toggle: true,
      checked: value,
      onTap: onChanged == null ? null : () => onChanged(!value),
      onLongPress: null,
      semanticLabel: semanticLabel,
      tooltip: tooltip,
      focusNode: focusNode,
      autofocus: autofocus,
      debugName: 'ExpressiveIconToggleButton',
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool>?>.has('onChanged', onChanged))
      ..add(EnumProperty<ExpressiveIconButtonKind>('kind', kind))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveIconButtonSize>(
          'size',
          size,
          defaultValue: ExpressiveIconButtonSize.small,
        ),
      )
      ..add(
        EnumProperty<ExpressiveIconButtonWidth>(
          'width',
          width,
          defaultValue: ExpressiveIconButtonWidth.uniform,
        ),
      )
      ..add(
        EnumProperty<ExpressiveIconButtonShape>(
          'shape',
          shape,
          defaultValue: ExpressiveIconButtonShape.round,
        ),
      )
      ..add(DiagnosticsProperty<bool>('vibrant', vibrant, defaultValue: true))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('tooltip', tooltip, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// The body of both icon buttons.
class _IconButtonBody extends StatelessWidget {
  const _IconButtonBody({
    required this.icon,
    required this.kind,
    required this.style,
    required this.size,
    required this.width,
    required this.shape,
    required this.vibrant,
    required this.toggle,
    required this.checked,
    required this.onTap,
    required this.onLongPress,
    required this.semanticLabel,
    required this.tooltip,
    required this.focusNode,
    required this.autofocus,
    required this.debugName,
  });

  final Widget icon;
  final ExpressiveIconButtonKind kind;

  /// Its style, over the theme's.
  final ExpressiveComponentThemeData? style;
  final ExpressiveIconButtonSize size;
  final ExpressiveIconButtonWidth width;
  final ExpressiveIconButtonShape shape;
  final bool vibrant;
  final bool toggle;
  final bool checked;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final String? tooltip;
  final FocusNode? focusNode;
  final bool autofocus;
  final String debugName;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final metrics = _IconMetrics.of(size);
    final enabled = onTap != null || onLongPress != null;
    final paint =
        _iconPaint(
          theme.colors,
          kind,
          ambient: _ambient(context, theme.colors),
          vibrant: vibrant,
          enabled: enabled,
          toggle: toggle,
          checked: checked,
        ).themed(
          theme.iconButtonTheme,
          expressiveComponentStates(
            enabled: enabled,
            selected: toggle && checked,
          ),
        );
    final round = shape == ExpressiveIconButtonShape.round;
    final shapes = theme.shapes;
    // In a button group the button joins the squish (Compose's ButtonGroup
    // animates any child through `Modifier.animateWidth`, `IconButton`
    // included), and the glyph stays centred in the width the group fixes
    // (the pressable's width probe). With no label to wrap, a neighbour's
    // squeeze may narrow it down to the glyph's own box.
    final glyph =
        (style?.iconSize ?? theme.iconButtonTheme.iconSize)?.resolve(
          const <WidgetState>{},
        ) ??
        metrics.iconSize;
    return ExpressiveSqueezeLimitScope(
      minWidth: glyph,
      child: ExpressivePressable(
        style: style,
        componentStyle: theme.iconButtonTheme,
        shapes: ExpressivePressShapes(
          shape: shapes.of(round ? metrics.round : metrics.square),
          pressed: shapes.of(metrics.pressed),
          selected: toggle
              ? shapes.of(
                  round ? metrics.selectedRound : metrics.selectedSquare,
                )
              : null,
        ),
        motion: ExpressiveIconButtonBehavior.pressMotion,
        color: paint.container,
        contentColor: paint.content,
        side: paint.side,
        selected: toggle && checked,
        role: toggle ? ExpressivePressRole.toggle : ExpressivePressRole.button,
        semanticLabel: semanticLabel,
        tooltip: tooltip,
        onPressed: onTap,
        onLongPress: onLongPress,
        onPressedChanged: ExpressiveButtonGroup.pressedHandlerOf(context),
        focusNode: focusNode,
        autofocus: autofocus,
        child: ExpressiveFillProbedWidth(
          child: ExpressiveStyledContent(
            minimumSize: metrics.container(width),
            iconSize: metrics.iconSize,
            child: expressiveIconChild(icon, selected: toggle && checked),
          ),
        ),
      ),
    );
  }
}
