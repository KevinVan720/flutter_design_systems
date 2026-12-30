/// Buttons: filled for the main action, plain, text only, and round ones for an
/// icon.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'parts/key_paint.dart';
import 'parts/named_bead.dart';
import 'surface.dart';
import 'theme.dart';

/// A button with a label. Use [GlossButton.filled] for the one main action on a
/// screen, the plain one for others and [GlossButton.text] for the least
/// important.
///
/// A null [onPressed] disables it.
///
/// ```dart
/// GlossButton.filled(child: Text('Plan the week'), onPressed: () {})
/// ```
class GlossButton extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A plain button, for any action but the main one.
  const GlossButton({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = GlossKeyKind.pearl;

  /// A button in the accent colour, for the one main action on a screen. With
  /// [isDestructiveAction] it is red, as for confirming in a dialog.
  const GlossButton.filled({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = GlossKeyKind.gel;

  /// A button without a surface, for the least important action. Its text lines
  /// up with the text around it; the tap target is larger.
  const GlossButton.text({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = GlossKeyKind.text;

  /// The label.
  final Widget child;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something: the text is red, or the whole
  /// button when it is [GlossButton.filled].
  final bool isDestructiveAction;

  /// The button's style, over the theme's for its kind.
  ///
  /// Doesn't use `mouseCursor`. Also uses `motion`.
  final GlossStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final GlossKeyKind _kind;

  /// Whether it has no surface ([GlossButton.text]).
  bool get isTextOnly => _kind == GlossKeyKind.text;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    if (_kind == GlossKeyKind.text) return _buildText(context, theme);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states, _) => glossKeyPaint(
        context,
        states,
        kind: _kind,
        label: child,
        icon: icon,
        destructive: isDestructiveAction,
        style: style,
        partStyle: _kind == GlossKeyKind.gel
            ? theme.filledButtonStyle
            : theme.buttonStyle,
      ),
    );
  }

  Widget _buildText(BuildContext context, GlossThemeData theme) {
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.textButtonStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        final colour =
            layered.foregroundColor ??
            (disabled
                ? c.textDisabled
                : isDestructiveAction
                ? c.danger
                : c.jadeText);
        final padding =
            layered.padding(Directionality.of(context)) ?? EdgeInsets.zero;
        final large = MediaQuery.textScalerOf(context).scale(10) >= 15;
        return RawTapTargetPadding(
          minSize: glossHitSize(context, layered),
          child: ConstrainedBox(
            constraints: glossConstraints(
              layered,
              minimum: Size(0, glossGrownHeight(context, theme.controlHeight)),
            ),
            child: _Pressed(
              motion: layered.motion,
              pressed: pressed,
              builder: (depth) => GlossGlazeHighlight(
                focused: focused,
                hovered: states.contains(WidgetState.hovered),
                pressed: states.contains(WidgetState.pressed),
                // An app's corners for the light, else its capsule.
                corners: glossCornersOf(
                  theme,
                  layered,
                  RawCorner.full,
                  Directionality.of(context),
                ),
                tint: true,
                child: Padding(
                  padding: padding,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 20,
                              color: colour,
                            ),
                            child: icon!,
                          ),
                          const SizedBox(width: GlossSpacing.tight + 2),
                        ],
                        Flexible(
                          child: DefaultTextStyle.merge(
                            maxLines: large ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: glossLetterpress(
                              theme.textTheme.label.copyWith(
                                color: Color.lerp(colour, c.text, 0.25 * depth),
                              ),
                              c.copyWith(
                                letterpress: c.letterpress.withValues(
                                  alpha: c.letterpress.a * (1 - depth),
                                ),
                              ),
                            ).merge(layered.textStyle),
                            child: RawLabel(
                              capHeightFactor: theme.typeface.capHeight,
                              child: child,
                            ),
                          ),
                        ),
                      ],
                    ),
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
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<GlossKeyKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

/// How far a control is pressed, 0 to 1, on Gloss's press spring, for one that
/// draws its own press.
class _Pressed extends StatefulWidget {
  const _Pressed({
    required this.pressed,
    required this.motion,
    required this.builder,
  });

  final RawMotion? motion;

  final bool pressed;
  final Widget Function(double depth) builder;

  @override
  State<_Pressed> createState() => _PressedState();
}

class _PressedState extends State<_Pressed>
    with SingleTickerProviderStateMixin {
  late final AnimationController _depth = AnimationController.unbounded(
    vsync: this,
    value: widget.pressed ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Pressed old) {
    super.didUpdateWidget(old);
    if (old.pressed != widget.pressed) {
      (widget.motion ?? GlossTheme.of(context).motion.colour).drive(
        _depth,
        widget.pressed ? 1 : 0,
        mode: RawMotionPolicy.of(context).mode,
      );
    }
  }

  @override
  void dispose() {
    _depth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _depth,
    builder: (context, _) => widget.builder(_depth.value.clamp(0.0, 1.0)),
  );
}

enum _IconButtonKind { pearl, gel, plain }

/// A round button with an icon. [GlossIconButton.filled] is for the main
/// action, [GlossIconButton.plain] has no surface. With [isSelected] it stays
/// down and its icon takes the accent colour.
///
/// ```dart
/// GlossIconButton(onPressed: () {}, icon: const Icon(LucideIcons.heart), tooltip: 'Save')
/// ```
class GlossIconButton extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A plain round button.
  const GlossIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.pearl;

  /// A round button in the accent colour, for the one main action on a screen.
  const GlossIconButton.filled({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : isSelected = null,
       _kind = _IconButtonKind.gel;

  /// An icon without a surface, for a bar or beside a field.
  const GlossIconButton.plain({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.plain;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// The icon.
  final Widget icon;

  /// What the button does, in a [GlossTooltip] and as its name for a screen
  /// reader.
  final String tooltip;

  /// Whether a toggle button is on; null when it isn't one, as
  /// `IconButton.isSelected`.
  final bool? isSelected;

  /// Its style, over [GlossThemeData.iconButtonStyle].
  ///
  /// Doesn't use `edge`, `padding`, `alignment`, `textStyle` and `mouseCursor`.
  /// Also uses `motion`.
  final GlossStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _IconButtonKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final bead = RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: isSelected ?? false,
      // A key that latches: a button that is selected while latched, as
      // Flutter's IconButton(isSelected:) reads.
      semanticSelected: isSelected,
      semanticLabel: tooltip,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final on = isSelected ?? false;
        final focus = glossGlazeOf(c, states);
        final size = glossBodySize(
          layered,
          Size.square(theme.controlHeight - 8),
        );
        final glyph = layered.iconSize ?? 20;
        if (_kind == _IconButtonKind.plain) {
          final colour =
              layered.foregroundColor ??
              (disabled
                  ? c.textDisabled
                  : on
                  ? c.jadeText
                  : c.text);
          return RawTapTargetPadding(
            minSize: glossHitSize(context, layered),
            child: SizedBox.fromSize(
              size: size,
              child: _Pressed(
                motion: layered.motion,
                pressed: pressed,
                builder: (depth) => GlossGlazeHighlight(
                  focused: states.contains(WidgetState.focused),
                  hovered: states.contains(WidgetState.hovered),
                  pressed: states.contains(WidgetState.pressed),
                  corners: glossCornersOf(
                    theme,
                    layered,
                    RawCorner.full,
                    Directionality.of(context),
                  ),
                  inside: true,
                  tint: true,
                  child: Center(
                    child: Transform.translate(
                      offset: Offset(0, depth),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: glyph,
                          color: colour,
                          shadows: [
                            Shadow(
                              color: c.letterpress.withValues(
                                alpha: c.letterpress.a * (1 - depth),
                              ),
                              offset: Offset(0, c.letterpressBelow ? 1 : -1),
                            ),
                          ],
                        ),
                        child: icon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        GlossSurfaceDecoration face;
        if (disabled) {
          face = GlossSurfaceDecoration.pearlOff(c);
        } else if (_kind == _IconButtonKind.gel) {
          face = GlossSurfaceDecoration.gel(c)
              .copyWith(travel: pressed ? 1 : 0);
        } else if (on) {
          // Latched in: sunk into its seat, its glyph lit.
          face = GlossSurfaceDecoration.well(c)
              .copyWith(foreground: c.jadeText, lift: -0.7);
        } else {
          face = GlossSurfaceDecoration.pearl(c)
              .copyWith(travel: pressed ? 1 : 0);
        }
        if (layered.backgroundColor != null) {
          face = face.glazed(layered.backgroundColor!);
        }
        face = face.copyWith(
          side: layered.side,
          shape: glossMould(layered, theme),
          depth: layered.depth,
          shadows: layered.shadows,
          foreground: layered.foregroundColor,
          focus: focus,
          // An app's corners for the bead, else its circle.
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.full,
            Directionality.of(context),
          ),
        );
        return RawTapTargetPadding(
          minSize: glossHitSize(context, layered),
          child: SizedBox.fromSize(
            size: size,
            child: AnimatedGlossSurface(
              motion: layered.motion,
              // Off the page it is a bead in its host's glaze, no shadow.
              decoration: glossSeated(context, face),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: glyph, color: layered.iconColor),
                  child: icon,
                ),
              ),
            ),
          ),
        );
      },
    );
    return glossNamed(context, tooltip, child: bead);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(EnumProperty<_IconButtonKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool glossHasFace(Widget? child) => switch (child) {
  GlossButton(:final isTextOnly) => !isTextOnly,
  GlossIconButton(:final _kind) => _kind != _IconButtonKind.plain,
  _ => false,
};
