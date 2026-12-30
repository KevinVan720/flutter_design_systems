/// Studio's buttons: [StudioButton], with a main and a text variant,
/// [StudioIconButton] and [StudioTransportKey].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/control_light.dart';
import 'parts/in_field.dart';
import 'parts/named_key.dart';

import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'pointer_light.dart';

enum _KeyKind { plain, lit, text }

/// A button. [StudioButton.lit] is for the main action of a page, dark grey
/// with a light and its label in the accent colour. [StudioButton.text] is a
/// label without a surface. [isDestructiveAction] puts each in the danger
/// colour.
///
/// It takes the width it is given when that is fixed, and that of its label
/// otherwise.
///
/// ```dart
/// StudioButton.lit(Text('Publish'), onPressed: () => publish())
/// ```
class StudioButton extends StatelessWidget {
  /// A button with [label].
  const StudioButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = _KeyKind.plain;

  /// A button for the main action of a page: dark grey, with a light and its
  /// label in the accent colour.
  const StudioButton.lit(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = _KeyKind.lit;

  /// A button without a surface, for less important actions.
  const StudioButton.text(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = _KeyKind.text;

  /// The label, in one line. It ends with an ellipsis when there is too little
  /// space.
  final Widget label;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something, as deleting; the button is then in
  /// the danger colour.
  final bool isDestructiveAction;

  /// Its style, over the one in the theme for its kind of button.
  ///
  /// Also uses `tapTargetSize` and `motion`.
  final StudioStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _KeyKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final name = studioPlainText(label);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      // One node named by its words, a glyph beside them or not. Words in a
      // widget of their own (a [StudioSwap], a [StudioCounter]) say themselves.
      semanticLabel: name,
      excludeSemantics: name != null,
      builder: (context, states, _) {
        final layered = RawStyleOf(_layers(theme), states);
        final face = layered.on(
          _face(
            theme,
            states,
            onPlate: StudioGroundScope.of(context) == StudioGround.plate,
          ),
        );
        final text = _kind == _KeyKind.text;
        final lit = _kind == _KeyKind.lit;
        final box = layered.grownBox(context, Size(0, theme.controlHeight));
        final disabled = states.contains(WidgetState.disabled);
        final padding =
            layered.padding(Directionality.of(context)) ??
            EdgeInsets.symmetric(
              horizontal:
                  (text ? StudioSpacing.small : StudioSpacing.regular + 2) +
                  theme.density.paddingDelta,
            );
        final words = DefaultTextStyle.merge(
          style: theme.textTheme.label
              .copyWith(
                color: face.foreground,
                fontWeight: lit ? FontWeight.w600 : FontWeight.w500,
                // A lit legend gives off its light.
                shadows: lit && !disabled
                    ? [
                        Shadow(
                          color: (face.foreground ?? theme.colors.onLitKey)
                              .withValues(alpha: 0.45),
                          blurRadius: 6,
                        ),
                      ]
                    : theme.legend.shadows(
                        theme.colors,
                        face.foreground ?? theme.colors.onKey,
                      ),
              )
              .merge(layered.textStyle),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: RawCapCenter(
            capHeightFactor: theme.capHeightFactor,
            child: StudioSlotText(label),
          ),
        );
        return RawTapTargetPadding(
          minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
          alignment: StudioInField.placeOf(context),
          child: ConstrainedBox(
            constraints: box.copyWith(
              minHeight: StudioInField.heightOf(context, box.minHeight),
            ),
            child: AnimatedStudioSurface(
              seated: true,
              decoration: face,
              style: layered,
              states: states,
              child: Padding(
                padding: padding,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (lit) ...[
                        StudioControlLamp(
                          on: !disabled,
                          states: states,
                          size: 6,
                          color: isDestructiveAction
                              ? theme.colors.danger
                              : theme.colors.lightInDark,
                        ),
                        const SizedBox(width: StudioSpacing.small),
                      ],
                      if (icon != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color: face.iconColor ?? face.foreground,
                          ),
                          child: icon!,
                        ),
                        const SizedBox(width: StudioSpacing.small),
                      ],
                      Flexible(child: words),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<StudioStyle?> _layers(StudioThemeData theme) => [
    style,
    if (isDestructiveAction) theme.components.destructiveButton,
    switch (_kind) {
      _KeyKind.plain => theme.components.button,
      _KeyKind.lit => theme.components.litButton,
      _KeyKind.text => theme.components.textButton,
    },
  ];

  StudioDecoration _face(
    StudioThemeData theme,
    Set<WidgetState> states, {
    bool onPlate = false,
  }) {
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    // A capped key on a plate stands in its socket; a legend alone has none.
    final disabledInk = studioUnpoweredInk(
      c,
      seated: onPlate && _kind != _KeyKind.text,
    );
    final pressed = states.contains(WidgetState.pressed);
    final cue = studioControlLight(states);
    Color legend(Color ink) => Color.lerp(ink, c.litLegend, cue)!;
    // The keyboard's light spills from the gap round the key. A destructive
    // legend is already lit red and a lit key's lamp is already on, so a
    // pointer shows there as a faint spill too; elsewhere it lifts the
    // legend.
    final edge = disabled
        ? c.focusRing.withValues(alpha: 0)
        : isDestructiveAction || _kind == _KeyKind.lit
        ? studioEdgeLight(c, states)
        : studioEdgeLight(c, states.difference(const {WidgetState.hovered}));
    switch (_kind) {
      case _KeyKind.text:
        return c.recessDecoration.copyWith(
          radius: theme.radiusKey,
          presence: pressed ? 1 : 0,
          focus: edge,
          foreground: disabled
              ? disabledInk
              : isDestructiveAction
              ? Color.lerp(c.dangerLegend, c.litLegend, cue * 0.35)!
              : legend(c.legend),
        );
      case _KeyKind.plain:
        return c.keyDecoration.copyWith(
          radius: theme.radiusKey,
          travel: pressed ? 1 : 0,
          focus: edge,
          foreground: disabled
              ? disabledInk
              : isDestructiveAction
              ? Color.lerp(c.keyDangerLegend, c.litLegend, cue * 0.35)!
              : legend(c.onKey),
          fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
          presence: disabled ? studioUnpowered : 1,
        );
      case _KeyKind.lit:
        // The graphite key. Disabled, it is an ordinary disabled key with
        // its lamp out: every key that can't be pressed looks the same.
        if (disabled) {
          return c.keyDecoration.copyWith(
            radius: theme.radiusKey,
            focus: edge,
            foreground: disabledInk,
            fill: Color.lerp(c.key, c.panelLow, 0.5),
            presence: studioUnpowered,
          );
        }
        // A destructive one is warmed by the danger light, apart from the
        // main key and from the key beside it.
        return (isDestructiveAction
                ? c.litKeyDangerDecoration
                : c.litKeyDecoration)
            .copyWith(
              radius: theme.radiusKey,
              travel: pressed ? 1 : 0,
              focus: edge,
            );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(EnumProperty<_KeyKind>('kind', _kind))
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

/// A button with only an icon. With [selected] true it stays pressed, with its
/// icon in the accent colour.
///
/// ```dart
/// StudioIconButton(icon: const Icon(LucideIcons.chevronLeft), tooltip: 'Back', onPressed: () => Navigator.pop(context))
/// ```
class StudioIconButton extends StatelessWidget {
  /// A button with [icon].
  const StudioIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.selected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The icon.
  final Widget icon;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// What it does, for its [StudioTooltip] and a screen reader.
  final String tooltip;

  /// Whether it stays pressed; null for a button that can't.
  final bool? selected;

  /// Its style, over [StudioComponentThemes.iconButton].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `tapTargetSize` and
  /// `motion`.
  final StudioStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final key = RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: selected ?? false,
      semanticSelected: selected,
      semanticLabel: tooltip,
      // The key's name is its tooltip; a glyph drawn as text is not read
      // after it.
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([
          style,
          theme.components.iconButton,
        ], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final latched = selected ?? false;
        final face = layered.on(
          c.keyDecoration
              .copyWith(
                radius: StudioTheme.of(context).radiusKey,
                travel: pressed || latched ? 1 : 0,
                fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
                presence: disabled ? studioUnpowered : 1,
                foreground: disabled
                    ? studioUnpoweredInk(
                        c,
                        seated:
                            StudioGroundScope.of(context) == StudioGround.plate,
                      )
                    : latched
                    ? c.litLegend
                    : c.onKey,
                focus: studioEdgeLight(c, states),
              )
              .backlitIf(
                c,
                latched && !disabled,
                focused: states.contains(WidgetState.focused),
              ),
        );
        final side =
            layered.minimumSize?.height ??
            StudioInField.heightOf(context, theme.controlHeight);
        return RawTapTargetPadding(
          minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
          alignment: StudioInField.placeOf(context),
          child: SizedBox.fromSize(
            size: layered.size(Size.square(side)),
            child: AnimatedStudioSurface(
              seated: true,
              decoration: face,
              style: layered,
              states: states,
              child: Center(
                // The glyph takes the surface's ink, eased with its face
                // from state to state.
                child: IconTheme.merge(
                  data: IconThemeData(size: layered.iconSize ?? 20),
                  child: icon,
                ),
              ),
            ),
          ),
        );
      },
    );
    return studioNamed(context, tooltip, child: key);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}

/// A large round button to play, pause or record. With [lit] it looks as the
/// main button does, as while it plays. With [record] it has a red light, which
/// is on while [lit].
///
/// ```dart
/// StudioTransportKey(icon: const Icon(LucideIcons.play), tooltip: 'Play', onPressed: play)
/// ```
class StudioTransportKey extends StatelessWidget {
  /// A round button with [icon].
  const StudioTransportKey({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.lit = false,
    this.record = false,
    this.size = 64,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.transportKey].
  ///
  /// Also uses `tapTargetSize`.
  final StudioStyle? style;

  /// The icon.
  final Widget icon;

  /// What it does, for its [StudioTooltip] and a screen reader.
  final String tooltip;

  /// Called when pressed; null disables the button.
  final VoidCallback? onPressed;

  /// Whether it is on, as while it plays or records.
  final bool lit;

  /// Whether it is a button to record, with a red light.
  final bool record;

  /// The diameter.
  final double size;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.transportKey,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final key = RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: tooltip,
      // The record key latches: a button that is selected while it records,
      // as Flutter's IconButton(isSelected:) reads.
      semanticSelected: record ? lit : null,
      builder: (context, states, _) {
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final base = lit && !record ? c.litKeyDecoration : c.keyDecoration;
        final face = base.copyWith(
          radius: size / 2,
          travel: pressed ? 1 : 0,
          fill: disabled ? Color.lerp(c.key, c.panelLow, 0.5) : null,
          presence: disabled ? studioUnpowered : 1,
          foreground: disabled
              ? c.disabled
              : lit && !record
              ? c.onLitKey
              : record
              ? c.dangerLegend
              : c.onKey,
          focus: studioEdgeLight(c, states),
        );
        final layered = RawStyleOf([
          style,
          theme.components.transportKey,
        ], states);
        return RawTapTargetPadding(
          minSize: studioMinTapTargetSize(context, layered.tapTargetSize),
          child: SizedBox.square(
            dimension: size,
            child: AnimatedStudioSurface(
              seated: true,
              decoration: layered.reliefOn(face),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      size: size * 0.38,
                      color: face.foreground,
                      shadows: lit && !record && !disabled
                          ? [
                              Shadow(
                                color:
                                    (face.foreground ?? theme.colors.onLitKey)
                                        .withValues(alpha: 0.45),
                                blurRadius: 6,
                              ),
                            ]
                          : theme.legend.shadows(
                              theme.colors,
                              face.foreground ?? theme.colors.onKey,
                            ),
                    ),
                    child: icon,
                  ),
                  if (record || lit)
                    Positioned(
                      top: size * 0.14,
                      child: StudioLamp(
                        on: lit && !disabled,
                        color: record ? c.danger : c.lightInDark,
                        size: 7,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return studioNamed(context, tooltip, child: key);
  }
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool studioHasFace(Widget? child) => switch (child) {
  StudioButton(:final _kind) => _kind != _KeyKind.text,
  StudioIconButton() => true,
  _ => false,
};
