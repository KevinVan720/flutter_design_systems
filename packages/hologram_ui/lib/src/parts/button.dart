import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { standard, primary, text }

/// A button with a label.
///
/// [HologramButton.primary] is for the main action of a page and is the brightest. [HologramButton.text] shows only its
/// label until it is hovered, pressed or focused. With [isDestructiveAction] a button has the danger colour. A press
/// sends a band of light up through the button, and the keyboard focus lights a bar at its bottom edge.
///
/// ```dart
/// HologramButton.primary(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Parts}
class HologramButton extends StatelessWidget {
  /// A button for any action.
  const HologramButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.standard;

  /// A button for the main action of a page.
  const HologramButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.primary;

  /// A button for a less important action, with only a label.
  const HologramButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Whether it has a border or a filled surface, unlike [HologramButton.text]. Not exported.
  @internal
  bool get isDrawnRound => _kind != _Kind.text;

  /// Called on a tap or Enter; null disables the button.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The label.
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something. The button has the danger colour then.
  final bool isDestructiveAction;

  /// Its style, over [HologramThemeData.buttonStyle], [HologramThemeData.primaryButtonStyle] or
  /// [HologramThemeData.textButtonStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `foregroundColor` for the label, `iconColor`, `textStyle`,
  /// `padding`, `minimumSize`, `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader says instead of the label.
  final String? semanticLabel;

  /// The states of the button, to read or to set.
  final WidgetStatesController? statesController;

  RawStyle? _themed(HologramThemeData theme) => switch (_kind) {
    _Kind.standard => theme.buttonStyle,
    _Kind.primary => theme.primaryButtonStyle,
    _Kind.text => theme.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, _themed(theme)];
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      builder: (context, states, _) {
        final look = RawStyleOf(layers, states);
        final c = theme.colors;
        final tone = isDestructiveAction ? HologramTone.danger : null;
        final primary = _kind == _Kind.primary;
        final rest = switch (_kind) {
          _Kind.primary => c.isDark ? c.ink : c.onSolid,
          _Kind.standard => c.ink,
          _Kind.text => isDestructiveAction ? c.danger : c.light,
        };
        final words =
            look.foregroundColor ??
            hologramWords(
              theme,
              states,
              primary && !c.isDark && states.contains(WidgetState.disabled)
                  ? c.inkFaint
                  : rest,
            );
        final dir = Directionality.of(context);
        final padding =
            look.padding(dir) ??
            // The vertical room lets a key grow with large text, so its
            // words never touch its edge.
            theme.density.padding(
              EdgeInsets.symmetric(
                horizontal: _kind == _Kind.text ? 12 : 18,
                vertical: 6,
              ),
            );
        final min = look.minimumSize;
        return RawTapTargetPadding(
          child: HologramSurface(
            kind: switch (_kind) {
              _Kind.standard => HologramSurfaceKind.control,
              _Kind.primary => HologramSurfaceKind.primary,
              _Kind.text => HologramSurfaceKind.quiet,
            },
            states: states,
            tone: tone,
            color: look.sideColor,
            effects: look.effects,
            radius: hologramRadiusOf(look, theme.controlRadius),
            raised: RaisedKeys.of(context),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: min?.width ?? 64),
              child: RawControlBox(
                minHeight:
                    min?.height ?? theme.density.height(theme.controlHeight),
                child: Padding(
                  padding: padding,
                  child: HologramLabel(
                    label: child,
                    icon: icon,
                    color: words,
                    iconColor: look.iconColor,
                    style: theme.textTheme.label.merge(look.textStyle),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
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

/// A round button with only an icon.
///
/// It shows its surface when it is hovered, pressed or focused, and while it is [selected].
///
/// ```dart
/// HologramIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)
/// ```
///
/// {@category Parts}
class HologramIconButton extends StatelessWidget {
  /// A button with an [icon], and with [semanticLabel] as its name for a screen reader.
  const HologramIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.outlined = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is on, for a button that switches something; null for all others.
  final bool? selected;

  /// Whether it always shows a border.
  final bool outlined;

  /// Its style, over [HologramThemeData.iconButtonStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `iconColor`, else `foregroundColor`, `iconSize`, `minimumSize`,
  /// `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.iconButtonStyle];
    final on = selected;
    return RawButton(
      mouseCursor: hologramCursor(layers),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      selected: on ?? false,
      semanticSelected: on,
      builder: (context, states, _) {
        final look = RawStyleOf(layers, states);
        final c = theme.colors;
        final glyph =
            look.iconColor ??
            look.foregroundColor ??
            hologramWords(theme, states, (on ?? false) ? c.ink : c.inkMuted);
        final size = look.iconSize ?? hologramGlyphSize(context, 20);
        // The key grows with its glyph at large text.
        final side = math.max(
          look.minimumSize?.height ?? theme.density.height(theme.controlHeight),
          size + 16,
        );
        return RawTapTargetPadding(
          child: HologramSurface(
            kind: outlined
                ? HologramSurfaceKind.control
                : HologramSurfaceKind.segment,
            states: states,
            color: look.sideColor,
            effects: look.effects,
            radius: hologramRadiusOf(look, hologramRoundEnd(theme, side / 2)),
            raised: RaisedKeys.of(context),
            child: SizedBox.square(
              dimension: side,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: glyph, size: size),
                  child: icon,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}
