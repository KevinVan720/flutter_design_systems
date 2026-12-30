/// Claymorphism's buttons.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'in_field.dart';
import 'shared/corners.dart';
import 'popovers.dart' show ClayTooltip;
import 'surface.dart';
import 'shared/mound.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// The kind of a button.
enum ClayButtonKind {
  /// A raised button, for any action that isn't the main one.
  clay,

  /// In the accent colour, for the main action of a screen.
  filled,

  /// Without a surface, for a less important action.
  text,
}

/// A button. [ClayButton.filled] is for the main action of a screen, and
/// [ClayButton.text], without a surface, for less important ones.
///
/// ```dart
/// ClayButton.filled(onPressed: () {}, child: const Text('Add habit'))
/// ```
class ClayButton extends StatelessWidget {
  /// A raised button, for any action that isn't the main one.
  const ClayButton({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = ClayButtonKind.clay;

  /// A button in the accent colour, for the main action of a screen. With
  /// [isDestructiveAction] it is red, such as for the button that deletes in a
  /// dialog.
  const ClayButton.filled({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = ClayButtonKind.filled;

  /// A button without a surface, for less important actions, such as in a row
  /// or a toast.
  const ClayButton.text({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = ClayButtonKind.text;

  /// The label, usually a [Text].
  final Widget child;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called when it is held.
  final VoidCallback? onLongPress;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something, such as deleting. The label is then
  /// red, or with [ClayButton.filled] the whole button.
  final bool isDestructiveAction;

  /// The style; it overrides the one for this kind of button in the theme:
  /// [ClayThemeData.buttonStyle], [ClayThemeData.filledButtonStyle] or
  /// [ClayThemeData.textButtonStyle].
  ///
  /// Also uses `alignment`, `mouseCursor` and `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final ClayButtonKind _kind;

  /// Makes a style for [style] or the theme from single values, as Material's
  /// `ElevatedButton.styleFrom`. [fill] and [foreground] are the same in every
  /// state; only a disabled button is fainter, unless [disabledForeground] is
  /// given. [depth] is how far the button is raised: 1 is the default, and 0 is
  /// flat.
  ///
  /// ```dart
  /// ClayButton.filled(onPressed: () {}, style: ClayButton.styleFrom(fill: const Color(0xFF2F9E8F), shape: const StadiumBorder()), child: const Text('Save'))
  /// ```
  static ClayStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
  }) => RawStyle.from(
    backgroundColor: fill,
    foregroundColor: foreground,
    iconColor: iconColor,
    disabledForegroundColor: disabledForeground,
    tones: const _ClayTones(),
    side: side,
    shape: shape,
    borderRadius: borderRadius,
    corners: corners,
    padding: padding,
    minimumSize: minimumSize,
    maximumSize: maximumSize,
    fixedSize: fixedSize,
    alignment: alignment,
    textStyle: textStyle,
    iconSize: iconSize,
    enabledMouseCursor: enabledMouseCursor,
    disabledMouseCursor: disabledMouseCursor,
    depth: depth,
    shadows: shadows,
    tapTargetSize: tapTargetSize,
    motion: motion,
  );

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: clayCursor([
        style,
        switch (_kind) {
          ClayButtonKind.filled => theme.filledButtonStyle,
          ClayButtonKind.text => theme.textButtonStyle,
          ClayButtonKind.clay => theme.buttonStyle,
        },
      ]),
      semanticLabel: clayTextOf(child),
      excludeSemantics: clayTextOf(child) != null,
      builder: (context, states, _) => ClayButtonSurface(
        states: states,
        kind: _kind,
        icon: icon,
        isDestructiveAction: isDestructiveAction,
        style: style,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<ClayButtonKind>('kind', _kind))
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

/// The surface of a button, without the pressing, for a control of your own.
///
/// ```dart
/// const ClayButtonSurface(states: {}, kind: ClayButtonKind.filled, child: Text('Save'))
/// ```
class ClayButtonSurface extends StatelessWidget {
  /// The surface of a button of [kind] with [child] on it.
  const ClayButtonSurface({
    super.key,
    required this.child,
    required this.states,
    this.kind = ClayButtonKind.clay,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
  });

  /// The label.
  final Widget child;

  /// The states to show.
  final Set<WidgetState> states;

  /// The kind of button.
  final ClayButtonKind kind;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// The style; it overrides the one for this [kind] of button in the theme.
  ///
  /// Also uses `alignment` and `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return kind == ClayButtonKind.text
        ? _words(context, theme, states)
        : _key(context, theme, states);
  }

  Widget _key(
    BuildContext context,
    ClayThemeData theme,
    Set<WidgetState> states,
  ) {
    final c = theme.colors;
    final filled = kind == ClayButtonKind.filled;
    final layered = RawStyleOf([
      style,
      filled ? theme.filledButtonStyle : theme.buttonStyle,
    ], states);
    final disabled = states.contains(WidgetState.disabled);
    final fill =
        layered.backgroundColor ??
        (filled ? (isDestructiveAction ? c.danger : c.accent) : c.clay);
    final words =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : filled
            ? c.onColor(fill)
            : isDestructiveAction
            ? c.dangerText
            : c.text);
    final radius = clayCornerRadius(theme, layered, RawCorner.medium);
    // A disabled key lies level with the ground: no float, as Material's
    // disabled keys lose their elevation.
    var face = disabled
        ? ClaySurfaceDecoration.flat(
            c,
            color: layered.backgroundColor,
            radius: radius,
          ).copyWith(shadowOpacity: 0)
        : ClaySurfaceDecoration.raised(c, color: fill, radius: radius);
    face = clayStyledDecoration(face, theme, layered, RawCorner.medium)
        .copyWith(
          press: states.contains(WidgetState.pressed) ? 1 : 0,
          lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
        );
    // Room above and below the words as well, so a key grows with large
    // text instead of its words filling it.
    final padding =
        layered.padding(Directionality.of(context)) ??
        theme.density.padding(
          const EdgeInsets.symmetric(
            horizontal: ClaySpacing.large,
            vertical: ClaySpacing.small,
          ),
          least: 4,
        );
    final height = ClayInField.heightOf(context, theme.controlHeight);
    return clayTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: clayBox(
          layered,
          Size(
            layered.minimumSize?.width ?? height,
            ClayInField.heightOf(
              context,
              clayGrownHeight(
                context,
                layered.minimumSize?.height ?? theme.controlHeight,
              ),
            ),
          ),
        ),
        child: AnimatedClaySurface(
          decoration: face,
          child: Padding(
            padding: padding,
            child: _content(theme, words, layered),
          ),
        ),
      ),
    );
  }

  Widget _words(
    BuildContext context,
    ClayThemeData theme,
    Set<WidgetState> states,
  ) {
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.textButtonStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final colour =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : isDestructiveAction
            ? c.dangerText
            : c.accentText);
    final padding =
        layered.padding(Directionality.of(context)) ?? EdgeInsets.zero;
    return clayTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: clayBox(
          layered,
          Size(
            layered.minimumSize?.width ?? 0,
            clayGrownHeight(
              context,
              layered.minimumSize?.height ?? theme.controlHeight,
            ),
          ),
        ),
        child: ClayPressDepth(
          pressed: states.contains(WidgetState.pressed),
          builder: (depth) => _Puff(
            states: states,
            child: Transform.translate(
              offset: Offset(0, depth),
              child: Padding(
                padding: padding,
                child: _content(
                  theme,
                  Color.lerp(colour, c.text, 0.3 * depth)!,
                  layered,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ClayThemeData theme, Color colour, RawStyleOf layered) {
    final weight = FontWeight.w600;
    final text = theme.textTheme.label
        .copyWith(
          color: colour,
          fontWeight: weight,
          fontVariations: clayWeight(weight),
        )
        .merge(layered.textStyle);
    return Align(
      alignment: layered.alignment ?? Alignment.center,
      widthFactor: 1,
      heightFactor: 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconTheme.merge(
              data: IconThemeData(size: layered.iconSize ?? 20, color: colour),
              child: icon!,
            ),
            const SizedBox(width: ClaySpacing.small),
          ],
          Flexible(
            child: claySlot(
              child,
              text,
              (w, s) => RawCapCenter(
                capHeightFactor: theme.capHeightFactor,
                child: Text(
                  w,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: s,
                ),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<ClayButtonKind>('kind', kind))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

/// Tells its [builder] how far something is pressed in, for a widget of your
/// own that is pressed like Claymorphism's buttons.
///
/// ```dart
/// ClayPressDepth(pressed: false, builder: (depth) => Opacity(opacity: 1 - depth / 4, child: const Text('Undo')))
/// ```
class ClayPressDepth extends StatefulWidget {
  /// Pressed in as [pressed] says.
  const ClayPressDepth({
    super.key,
    required this.pressed,
    required this.builder,
  });

  /// Whether it is pressed.
  final bool pressed;

  /// Builds the widget; `depth` is from 0 to 1, for fully pressed in.
  final Widget Function(double depth) builder;

  @override
  State<ClayPressDepth> createState() => _ClayPressDepthState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'));
  }
}

class _ClayPressDepthState extends State<ClayPressDepth>
    with SingleTickerProviderStateMixin {
  late final AnimationController _depth = AnimationController.unbounded(
    vsync: this,
    value: widget.pressed ? 1 : 0,
  );

  @override
  void didUpdateWidget(ClayPressDepth old) {
    super.didUpdateWidget(old);
    if (old.pressed != widget.pressed) {
      final policy = RawMotionPolicy.of(context);
      _depth.springTo(
        widget.pressed ? 1 : 0,
        policy.spatial(
          dampingRatio: ClayTheme.of(context).motion.pressSpring.dampingRatio,
          stiffness: ClayTheme.of(context).motion.pressSpring.stiffness,
        ),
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

/// The light surface behind a text button while the mouse is over it or it has
/// the focus.
class _Puff extends StatelessWidget {
  const _Puff({required this.states, required this.child});

  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final focused = states.contains(WidgetState.focused);
    final up = !states.contains(WidgetState.disabled);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        PositionedDirectional(
          start: -ClaySpacing.small,
          end: -ClaySpacing.small,
          top: ClaySpacing.tight,
          bottom: ClaySpacing.tight,
          child: AnimatedClaySurface(
            decoration: clayMound(
              c,
              {
                if (up && focused) WidgetState.focused,
                if (up && states.contains(WidgetState.hovered))
                  WidgetState.hovered,
              },
              radius: theme.shapeScheme.corners.medium,
            ).copyWith(focus: up && focused ? 1 : 0, focusColor: c.focus),
          ),
        ),
        child,
      ],
    );
  }
}

enum _IconKind { clay, filled, plain }

/// A round button with only an icon. [ClayIconButton.filled] is for the main
/// action of a screen, and [ClayIconButton.plain], without a surface, for a bar
/// or a field.
///
/// With [isSelected] it is a button that is switched on and off.
///
/// ```dart
/// ClayIconButton(onPressed: () {}, icon: const Icon(IconData(0x41)), tooltip: 'Edit')
/// ```
class ClayIconButton extends StatelessWidget {
  /// A raised button.
  const ClayIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconKind.clay;

  /// A round button in the accent colour, for the one main action on a screen.
  const ClayIconButton.filled({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : isSelected = null,
       _kind = _IconKind.filled;

  /// An icon without a surface, for a bar or beside a field.
  const ClayIconButton.plain({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconKind.plain;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon.
  final Widget icon;

  /// What the button does, shown in a [ClayTooltip]. It is also the name for a
  /// screen reader.
  final String tooltip;

  /// Whether it is on; null for a button that isn't switched on and off.
  final bool? isSelected;

  /// The style; it overrides [ClayThemeData.iconButtonStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `mouseCursor` and
  /// `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _IconKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // A tooltip an app put round the ball stands in its own one's place, and the
    // ball then says its name itself.
    final named = tooltip.isEmpty || RawTooltipSemantics.isRound(context);
    final ball = RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      semanticLabel: named ? tooltip : null,
      excludeSemantics: true,
      mouseCursor: clayCursor([style, theme.iconButtonStyle]),
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        // The ball's side (a style's `minimumSize` names it, as Clay's
        // always has), then the style's sizes on each axis they give.
        Size box(double side) => layered.sizeOf(Size.square(side));
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        final on = isSelected ?? false;
        final side =
            layered.minimumSize?.height ??
            ClayInField.heightOf(context, theme.controlHeight - 4);
        final round = clayRoundEnd(theme, side / 2);
        final glyph = layered.iconSize ?? 20;
        if (_kind == _IconKind.plain) {
          final colour =
              layered.foregroundColor ??
              (disabled
                  ? c.textDisabled
                  : on
                  ? c.accentText
                  : c.text);
          return clayTapTarget(
            context,
            layered,
            child: SizedBox.fromSize(
              size: box(side),
              child: AnimatedClaySurface(
                // A bare glyph shows its press and its focus as a small well
                // opening under it.
                decoration: ClaySurfaceDecoration.well(c, radius: round)
                    .copyWith(
                      lightOpacity: pressed || focused ? null : 0,
                      shadeOpacity: pressed || focused ? null : 0,
                      color: pressed || focused
                          ? null
                          : c.well.withValues(alpha: 0),
                      focus: focused ? 1 : 0,
                    ),
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(size: glyph, color: colour),
                    child: icon,
                  ),
                ),
              ),
            ),
          );
        }
        final filled = _kind == _IconKind.filled;
        final fill = layered.backgroundColor ?? (filled ? c.accent : c.clay);
        ClaySurfaceDecoration face;
        if (disabled) {
          face = ClaySurfaceDecoration.flat(
            c,
            radius: round,
          ).copyWith(shadowOpacity: 0);
        } else if (on) {
          // Held on, the ball warms toward the accent (or takes its style's
          // fill): what is chosen takes colour and stands up.
          face = ClaySurfaceDecoration.raised(
            c,
            color: layered.backgroundColor ?? clayChosenFill(c),
            radius: round,
          );
        } else {
          face = ClaySurfaceDecoration.raised(c, color: fill, radius: round);
        }
        face =
            clayStyledDecoration(
              face,
              theme,
              layered,
              RawCorner.medium,
              own: round,
            ).copyWith(
              press: pressed ? 1 : 0,
              lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
              focus: focused ? 1 : 0,
            );
        final colour =
            layered.foregroundColor ??
            (disabled
                ? c.textDisabled
                : on
                ? c.onColor(layered.backgroundColor ?? clayChosenFill(c))
                : filled
                ? c.onColor(fill)
                : c.text);
        return clayTapTarget(
          context,
          layered,
          child: SizedBox.fromSize(
            size: box(side),
            child: AnimatedClaySurface(
              decoration: face,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: glyph, color: colour),
                  child: icon,
                ),
              ),
            ),
          ),
        );
      },
    );
    return named ? ball : ClayTooltip(message: tooltip, child: ball);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(EnumProperty<_IconKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

// Clay's rule for a style made from single colours: the clay keeps its
// colour in every state, as Clay answers a press, a hover and focus with its
// relief and rim; disabled, its words fade to 38 %.
final class _ClayTones extends RawStateTones {
  const _ClayTones();

  @override
  Color fill(Color base, Set<WidgetState> states) => base;

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? base.withValues(alpha: base.a * 0.38)
      : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool clayHasFace(Widget? child) => switch (child) {
  ClayButton(:final _kind) => _kind != ClayButtonKind.text,
  ClayIconButton(:final _kind) => _kind != _IconKind.plain,
  _ => false,
};
