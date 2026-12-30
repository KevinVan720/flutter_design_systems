/// Buttons with a label, and buttons with only an icon.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'button_look.dart';
import 'corners.dart';
import 'plate.dart';
import 'states.dart';
import 'theme.dart';
import 'ground.dart';
import 'merge.dart';

/// A button with a label and an optional [icon].
///
/// Use [LacquerButton.primary] once on a page, for its main action, and
/// [LacquerButton.text] for the least important ones.
///
/// ```dart
/// LacquerButton.primary(onPressed: save, child: const Text('Save book'))
/// ```
class LacquerButton extends StatelessWidget {
  /// A plain button.
  const LacquerButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : _kind = LacquerButtonKind.lacquer;

  /// The button for the main action of a page.
  const LacquerButton.primary({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : _kind = LacquerButtonKind.primary;

  /// A button without a surface, for a less important action.
  const LacquerButton.text({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : _kind = LacquerButtonKind.text;

  final LacquerButtonKind _kind;

  /// Whether it has a surface; only [LacquerButton.text] has none.
  @internal
  bool get isDrawnRound => _kind != LacquerButtonKind.text;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label. A [Text] is written in capitals.
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something, such as deleting. The button then
  /// has the colour of errors.
  final bool isDestructiveAction;

  /// Its style, over the theme's for its kind of button.
  ///
  /// Also uses `sideColor`.
  final LacquerStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  LacquerStyle? _themed(LacquerThemeData t) => switch (_kind) {
    LacquerButtonKind.lacquer => t.buttonStyle,
    LacquerButtonKind.primary => t.primaryButtonStyle,
    LacquerButtonKind.text => t.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) {
          final layered = RawStyleOf([style, _themed(theme)], states);
          final dir = Directionality.of(context);
          final off = states.contains(WidgetState.disabled);
          final c = theme.colors;
          final look = lacquerButtonLook(
            theme,
            _kind,
            off: off,
            danger: isDestructiveAction,
          );
          final ink = layered.foregroundColor ?? look.ink;
          final shape = lacquerShape(
            theme,
            _kind == LacquerButtonKind.text
                ? RawCorner.extraSmall
                : RawCorner.small,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          );
          final plate = LacquerPlate(
            shape: shape,
            colors: c,
            fill: layered.backgroundColor ?? look.fill,
            brass: look.brass && layered.backgroundColor == null ? 1 : 0,
            flush: true,
            edge: layered.sideColor ?? look.edge,
            side: lacquerStateSide(layered, theme),
            stroke: theme.stroke,
            inlayInset: LacquerTheme.of(context).metrics.inlayInset,
            inlay: look.inlay,
            overlay: _kind == LacquerButtonKind.text
                ? ink.withValues(alpha: 0.06 * v.hover)
                : lacquerPlateOverlay(
                    v,
                    look.brass ? c.onMetal : ink,
                    metal: c.metal,
                    brass: look.brass ? 1 : 0,
                    sheen: theme.ornament.polish,
                    fill: look.fill,
                    // In light mode a press polishes the main action's lacquer
                    // well toward brass, as far as the theme's polish goes.
                    polish:
                        _kind == LacquerButtonKind.primary &&
                            c.brightness != Brightness.dark &&
                            !isDestructiveAction &&
                            !off &&
                            look.fill != null &&
                            theme.ornament.polish > 0
                        ? 0.6 * theme.ornament.polish
                        : null,
                  ),
            lines: look.lines,
            linesT: v.focus,
            linesInset: _kind == LacquerButtonKind.text ? 3 : 8,
            trim: _kind == LacquerButtonKind.text
                ? null
                : LacquerMerge.resolve(context, kind: LacquerButton) ==
                      LacquerMerge.separate
                ? theme.trim
                : LacquerGroundScope.trimOf(context, theme.trim),
            trimColor: off
                ? look.edge
                : look.brass
                ? c.inlayOnMetal
                : look.inlay.a > 0
                ? look.inlay
                : (layered.sideColor ?? look.edge),
          );
          final padding =
              layered.padding(dir) ??
              EdgeInsets.symmetric(
                horizontal:
                    (_kind == LacquerButtonKind.text ? 12 : 22) +
                    theme.density.paddingDelta,
                // Room above and below the words once they outgrow the
                // button's height (a large text size, a second line); at
                // 1x the height holds them with more.
                vertical: LacquerSpacing.small,
              );
          final textStyle = theme.textTheme.button
              .copyWith(color: ink)
              .merge(layered.textStyle);
          return RawTapTargetPadding(
            child: ConstrainedBox(
              constraints: lacquerConstraints(
                layered,
                minHeight: lacquerGrownHeight(
                  context,
                  theme.metrics.controlHeight,
                ),
                minWidth: _kind == LacquerButtonKind.text ? 48 : 72,
              ),
              child: Transform.translate(
                offset: Offset(0, v.press),
                child: CustomPaint(
                  painter: LacquerPlatePainter(plate, dir),
                  child: Padding(
                    padding: padding,
                    child: Opacity(
                      opacity: _kind == LacquerButtonKind.text
                          ? 1 - 0.3 * v.press
                          : 1,
                      child: LacquerLabel(
                        icon: icon,
                        iconSize: layered.iconSize ?? 17,
                        style: textStyle,
                        maxLines: 2,
                        child: lacquerCaps(child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LacquerButtonKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

/// An icon and a label side by side, as in a button, a chip or a tab.
class LacquerLabel extends StatelessWidget {
  /// A label with [child].
  const LacquerLabel({
    super.key,
    required this.child,
    required this.style,
    this.icon,
    this.iconSize = 17,
    this.gap = LacquerSpacing.small,
    this.maxLines = 1,
  });

  /// The text.
  final Widget child;

  /// The text style. The icon takes its colour.
  final TextStyle style;

  /// An icon before the label.
  final Widget? icon;

  /// The size of the icon. It grows with the text size of the user.
  final double iconSize;

  /// The space between the icon and the label.
  final double gap;

  /// The most lines the label can have. A longer one ends in "…".
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final words = DefaultTextStyle(
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: RawCapCenter(
        capHeightFactor: lacquerCapHeightFactor,
        child: child,
      ),
    );
    return IconTheme.merge(
      data: IconThemeData(
        color: style.color,
        size: MediaQuery.textScalerOf(context).scale(iconSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, SizedBox(width: gap)],
          Flexible(child: words),
        ],
      ),
    );
  }
}

/// A square button with an icon. Give it a [semanticLabel].
///
/// ```dart
/// LacquerIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)
/// ```
class LacquerIconButton extends StatelessWidget {
  /// A button with [icon].
  const LacquerIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [LacquerThemeData.iconButtonStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `sideColor`.
  final LacquerStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether it is on, for a button that switches something.
  final bool selected;

  /// The width and height.
  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: selected,
      // On, a toggle button: a button that is selected, as Flutter's
      // IconButton(isSelected:) reads; off, a plain button.
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) {
          final c = theme.colors;
          final layered = RawStyleOf([style, theme.iconButtonStyle], states);
          final off = states.contains(WidgetState.disabled);
          final ink =
              layered.foregroundColor ??
              (off ? c.textDisabled : (selected ? c.accent : c.text));
          final box = lacquerSizeOf(
            layered,
            Size.square(layered.minimumSize?.shortestSide ?? size),
          );
          return RawTapTargetPadding(
            child: SizedBox.fromSize(
              size: box,
              child: Transform.translate(
                offset: Offset(0, v.press),
                child: CustomPaint(
                  painter: LacquerPlatePainter(
                    LacquerPlate(
                      shape: lacquerShape(
                        theme,
                        RawCorner.small,
                        corners: layered.corners,
                        shape: layered.shape,
                        borderRadius: layered.borderRadius,
                      ),
                      colors: c,
                      fill: layered.backgroundColor,
                      edge: layered.sideColor ?? const Color(0x00000000),
                      side: lacquerStateSide(layered, theme),
                      overlay: lacquerPlateOverlay(
                        v,
                        c.text,
                        metal: c.metal,
                        sheen: theme.ornament.polish,
                      ),
                      lines: c.accent,
                      linesT: v.focus,
                      linesInset: 4,
                      stroke: theme.stroke,
                    ),
                    Directionality.of(context),
                  ),
                  child: Center(
                    // A letter for a glyph ("B") takes the glyph's ink too.
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: ink),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: ink,
                          size: layered.iconSize ?? 20,
                        ),
                        child: icon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}
