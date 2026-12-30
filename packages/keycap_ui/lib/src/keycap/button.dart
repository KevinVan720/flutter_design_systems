/// Keycap's buttons and link, and the keys of a keyboard shortcut.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'in_field.dart';
import 'parts/backlight.dart';
import 'parts/spring_value.dart';
import 'parts/words_room.dart';
import 'theme.dart';

enum _ButtonKind { alpha, modifier, accent, text }

/// A button. [KeycapButton.accent] is for the main action of a screen,
/// [KeycapButton.modifier] for a less important one beside it, and
/// [KeycapButton.text], without a surface, for the least important ones.
///
/// ```dart
/// KeycapButton.accent(onPressed: save, child: const Text('Save note'))
/// ```
class KeycapButton extends StatelessWidget {
  /// A light button, for any action that isn't the main one.
  const KeycapButton({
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
  }) : _kind = _ButtonKind.alpha;

  /// A darker button, for a less important action beside the main one.
  const KeycapButton.modifier({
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
  }) : _kind = _ButtonKind.modifier;

  /// A button in the accent colour, for the main action of a screen. With
  /// [isDestructiveAction] it is red, for a dialog that asks before something
  /// is destroyed.
  const KeycapButton.accent({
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
  }) : _kind = _ButtonKind.accent;

  /// A button without a surface, for the least important actions.
  const KeycapButton.text({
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
  }) : _kind = _ButtonKind.text;

  final _ButtonKind _kind;

  /// Makes a style for [style] or the theme from single values, as Material's
  /// `ElevatedButton.styleFrom`. The colours change a little while the button
  /// is pressed or disabled. What you leave out stays as usual.
  ///
  /// ```dart
  /// KeycapButton(onPressed: save, style: KeycapButton.styleFrom(fill: const Color(0xFF2F6F4E), foreground: const Color(0xFFFFFFFF)), child: const Text('Save'))
  /// ```
  static KeycapStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? edge,
    Color? disabledFill,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    List<BoxShadow>? shadows,
    double? depth,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    Size? tapTargetSize,
    RawMotion? motion,
    KeycapStrength? strength,
  }) =>
      RawStyle.from(
        backgroundColor: fill,
        foregroundColor: foreground,
        iconColor: iconColor,
        sideColor: edge,
        disabledBackgroundColor: disabledFill,
        disabledForegroundColor: disabledForeground,
        tones: const KeycapStateTones(),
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
      ).copyWith(
        slots: strength == null
            ? null
            : {keycapStrength: WidgetStatePropertyAll(strength)},
      );

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called when it is held.
  final VoidCallback? onLongPress;

  /// The label, usually a [Text]. It can take two lines, or three in a large
  /// text size.
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// The style; it overrides that of its kind in the theme, such as
  /// [KeycapThemeData.buttonStyle] or [KeycapThemeData.accentButtonStyle]. Also
  /// uses `iconColor`, `alignment`, `iconSize`, `mouseCursor`, `tapTargetSize`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final KeycapStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader, if the label isn't enough.
  final String? semanticLabel;

  KeycapStyle? _themed(KeycapThemeData theme) => switch (_kind) {
    _ButtonKind.alpha => theme.buttonStyle,
    _ButtonKind.modifier => theme.modifierButtonStyle,
    _ButtonKind.accent => theme.accentButtonStyle,
    _ButtonKind.text => theme.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final backlit = !MediaQuery.highContrastOf(context);
    final row = KeycapKeyLine.of(context);
    return RawButton(
      mouseCursor: keycapCursor([style, _themed(theme)]),
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, _themed(theme)], states);
        final strength = row ?? keycapStrengthOf(theme, layered);
        final height = KeycapInField.heightOf(
          context,
          KeycapMetrics.grown(
            context,
            layered.minimumSize?.height ?? keycapHeight(theme, strength),
            theme.textTheme.label,
          ),
        );
        final walls = keycapWalls(theme, theme.controlHeight, strength);
        final dir = Directionality.of(context);
        final textStyle = theme.textTheme.label.merge(layered.textStyle);
        if (_kind == _ButtonKind.text) {
          final printed = _PrintedLegend(
            states: states,
            destructive: isDestructiveAction,
            height: height,
            // Its words stand where a cap's of its height do, on the top
            // face over the front wall, so a printed key beside a cap
            // shares its centre line.
            strength: strength,
            inRow: row != null && layered.padding(dir) == null,
            padding:
                layered.padding(dir) ??
                EdgeInsets.symmetric(
                  horizontal: 12 + theme.density.paddingDelta / 2,
                ),
            foreground: layered.foregroundColor,
            iconColor: layered.iconColor,
            textStyle: textStyle,
            iconSize: layered.iconSize ?? 18,
            icon: icon,
            tapTargetSize: layered.tapTargetSize,
            motion: layered.motion,
            child: keycapLegend(context, layered, child),
          );
          return keycapSized(layered, printed);
        }
        final kind = switch (_kind) {
          _ButtonKind.accent =>
            isDestructiveAction ? KeycapKind.danger : KeycapKind.accent,
          _ButtonKind.modifier when !isDestructiveAction => KeycapKind.modifier,
          _ => KeycapKind.alpha,
        };
        var face = keycapKeyDecoration(
          theme,
          kind,
          states,
          backlit: backlit,
          strength: strength,
          ground: KeycapGroundScope.of(context),
        );
        if (isDestructiveAction &&
            kind == KeycapKind.alpha &&
            !states.contains(WidgetState.disabled)) {
          // Danger's words for a key's top ([KeycapColors.dangerOnKey]).
          face = face.copyWith(legend: theme.colors.dangerOnKey);
        }
        face = layered.on(face, theme.shapeScheme.corners);
        final side = 18 + theme.density.paddingDelta;
        final padding =
            layered.padding(dir) ?? keycapLegendPadding(theme, side, strength);
        Widget legend = _Legend(
          icon: icon,
          iconSize: layered.iconSize ?? 18,
          textStyle: textStyle.copyWith(color: face.legend),
          color: face.legend,
          iconColor: layered.iconColor,
          // The words' room over and under them on the cap's top face.
          face:
              layered.padding(dir) == null &&
                  layered.alignment == null &&
                  keycapLegendAlignment(theme, strength) == Alignment.center
              ? height - walls.back - walls.front
              : 0,
          child: child,
        );
        final placed = layered.alignment;
        legend = placed == null
            ? keycapLegendPlaced(theme, legend, strength)
            : Align(
                alignment: placed,
                widthFactor: 1,
                heightFactor: 1,
                child: legend,
              );
        return RawTapTargetPadding(
          minSize: layered.tapTargetSize,
          child: keycapSized(
            layered,
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: height,
                minWidth: layered.minimumSize?.width ?? 64,
              ),
              child: AnimatedKeycapCap(
                motion: layered.motion,
                decoration: face,
                walls: walls,
                child: Padding(
                  padding: padding.resolve(dir),
                  child: keycapLegend(context, layered, legend),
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
      ..add(EnumProperty<_ButtonKind>('kind', _kind))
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// A glyph and words, centred on the words' capitals.
class _Legend extends StatelessWidget {
  const _Legend({
    required this.icon,
    required this.iconSize,
    required this.textStyle,
    required this.color,
    required this.child,
    this.iconColor,
    this.face = 0,
  });

  final Widget? icon;
  final double iconSize;
  final TextStyle textStyle;
  final Color color;
  // How high the face under the words is, when they stand in its middle.
  final double face;
  // The glyph's ink when a style gives one ([RawStyle.iconColor]).
  final Color? iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final type = textStyle.merge(switch (child) {
      final Text legend => legend.style,
      _ => null,
    });
    final line = scaler.scale(type.fontSize ?? 15) * (type.height ?? 1.3);
    // What a key does is worth a second line before an ellipsis, and a third in
    // the large text a reader asked for.
    final most = scaler.scale(16) > 20 ? 3 : 2;
    final words = DefaultTextStyle(
      style: textStyle,
      maxLines: most,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: KeycapWordsRoom(
        // Two lines stand clear of the key's walls. One line keeps the height it
        // had: this is the room it leaves in it.
        room: child is Text ? ((face - line) / 2).clamp(0, 6) : 0,
        line: line,
        lines: switch (child) {
          Text(:final maxLines?) => maxLines,
          _ => most,
        },
        child: RawCapCenter(child: child),
      ),
    );
    // The glyph grows with the legend's words beside it.
    return IconTheme.merge(
      data: IconThemeData(
        color: iconColor ?? color,
        size: MediaQuery.textScalerOf(context).scale(iconSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: KeycapSpacing.small),
          ],
          Flexible(child: words),
        ],
      ),
    );
  }
}

// A legend printed on the case: no cap, in the ink (cobalt is the main key's
// alone; a loss prints in the danger ink). It dims as it is pressed and is
// ringed by the focus band when it holds focus.
class _PrintedLegend extends StatelessWidget {
  const _PrintedLegend({
    required this.states,
    required this.destructive,
    required this.height,
    required this.padding,
    required this.foreground,
    required this.textStyle,
    required this.iconSize,
    required this.icon,
    required this.child,
    this.iconColor,
    this.tapTargetSize,
    this.motion,
    required this.strength,
    required this.inRow,
  });

  // The strength of the caps it stands in line with, and whether that is in a
  // row of keys.
  final KeycapStrength strength;
  final bool inRow;
  final Set<WidgetState> states;
  final bool destructive;
  final double height;
  final EdgeInsets padding;
  final Color? foreground;
  final Color? iconColor;
  final Size? tapTargetSize;
  final RawMotion? motion;
  final TextStyle textStyle;
  final double iconSize;
  final Widget? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final rest = disabled
        ? c.textDisabled
        : foreground ?? (destructive ? c.dangerText : c.text);
    final down = disabled || destructive
        ? rest
        : Color.lerp(rest, c.textMuted, 0.7)!;
    final focused = states.contains(WidgetState.focused);
    final walls = keycapWalls(theme, height, strength);
    // In a row of keys that print their words in a corner, over or under its
    // own what is over or under theirs.
    final over = inRow
        ? keycapLegendPadding(
            theme,
            0,
            strength,
          ).resolve(Directionality.of(context))
        : EdgeInsets.zero;
    final room = EdgeInsets.only(
      top: walls.back + over.top,
      bottom: walls.front + over.bottom,
    );
    return RawTapTargetPadding(
      minSize: tapTargetSize,
      child: KeycapSpringValue(
        value: focused ? 1 : 0,
        spring: motion ?? KeycapTheme.of(context).motion.colour,
        spatial: false,
        // The keyboard's focus: the backlight under the legend.
        builder: (context, f, child) => CustomPaint(
          painter: KeycapLegendLight(
            keycapFocusLight(c).withValues(alpha: f.clamp(0.0, 1.0)),
            inset: padding.resolve(Directionality.of(context)),
          ),
          child: child,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Padding(
            padding: padding + room,
            child: KeycapSpringValue(
              value: pressed ? 1 : 0,
              spring: motion ?? KeycapTheme.of(context).motion.colour,
              spatial: false,
              builder: (context, t, _) {
                final color = Color.lerp(rest, down, t.clamp(0.0, 1.0))!;
                final legend = _Legend(
                  icon: icon,
                  iconSize: iconSize,
                  textStyle: textStyle.copyWith(color: color),
                  color: color,
                  iconColor: iconColor,
                  child: child,
                );
                return inRow
                    ? keycapLegendPlaced(theme, legend, strength)
                    : legend;
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives buttons side by side the same height, with their labels on one line.
/// It only matters if some of them have a different [KeycapStrength]; the
/// strongest one then counts for all. Keycap's dialogs, sheets and banners do
/// this themselves.
///
/// ```dart
/// KeycapKeyLine(keys: [cancel, save], child: Row(children: [cancel, save]))
/// ```
class KeycapKeyLine extends StatelessWidget {
  /// The buttons [keys], which are in [child].
  const KeycapKeyLine({super.key, required this.keys, required this.child});

  /// The buttons side by side. Only a [KeycapButton] and a [KeycapIconButton]
  /// count.
  final Iterable<Widget?> keys;

  /// The row with the buttons.
  final Widget child;

  /// The strength of the buttons in the row round [context]; null outside one.
  static KeycapStrength? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KeyLineScope>()?.strength;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    KeycapStrength? strongest;
    for (final key in keys) {
      final strength = switch (key) {
        KeycapButton(_kind: _ButtonKind.text) => null,
        KeycapButton(:final style) => keycapStrengthOf(
          theme,
          RawStyleOf([style, key._themed(theme)], const {}),
        ),
        KeycapIconButton(:final style) => keycapStrengthOf(
          theme,
          RawStyleOf([style, theme.iconButtonStyle], const {}),
        ),
        _ => null,
      };
      if (strength != null &&
          (strongest == null || strength.index < strongest.index)) {
        strongest = strength;
      }
    }
    return _KeyLineScope(strength: strongest, child: child);
  }
}

class _KeyLineScope extends InheritedWidget {
  const _KeyLineScope({required this.strength, required super.child});

  final KeycapStrength? strength;

  @override
  bool updateShouldNotify(_KeyLineScope oldWidget) =>
      strength != oldWidget.strength;
}

/// A square button with only an icon. With [isSelected] it can be switched on
/// and off.
///
/// ```dart
/// KeycapIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', isSelected: bold, onPressed: toggleBold)
/// ```
class KeycapIconButton extends StatelessWidget {
  /// A button with [icon].
  const KeycapIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.accent = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader. For a tooltip, put a `KeycapTooltip` round
  /// the button.
  final String semanticLabel;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on; null for a button that isn't switched on and off.
  final bool? isSelected;

  /// Whether it is in the accent colour, for the main action of a screen.
  final bool accent;

  /// The style; it overrides [KeycapThemeData.iconButtonStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `iconColor`, `alignment`,
  /// `iconSize`, `mouseCursor`, `tapTargetSize`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final KeycapStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final backlit = !MediaQuery.highContrastOf(context);
    final row = KeycapKeyLine.of(context);
    return RawButton(
      mouseCursor: keycapCursor([style, theme.iconButtonStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      // A toggle button: a button, selected while on, as Flutter's
      // `IconButton(isSelected:)` says it.
      semanticSelected: isSelected,
      excludeSemantics: true,
      selected: isSelected ?? false,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final strength = row ?? keycapStrengthOf(theme, layered);
        var face = keycapKeyDecoration(
          theme,
          accent ? KeycapKind.accent : KeycapKind.alpha,
          states,
          latched: isSelected ?? false,
          backlit: backlit,
          strength: strength,
          ground: KeycapGroundScope.of(context),
        );
        face = layered.on(face, theme.shapeScheme.corners);
        final side =
            layered.minimumSize?.height ??
            KeycapInField.heightOf(context, keycapHeight(theme, strength));
        final fixed = layered.fixedSize;
        final most = layered.maximumSize;
        double sized(double? given, double? limit) => math.min(
          given != null && given.isFinite ? given : side,
          limit ?? double.infinity,
        );
        return RawTapTargetPadding(
          minSize: layered.tapTargetSize,
          child: SizedBox(
            width: sized(fixed?.width, most?.width),
            height: sized(fixed?.height, most?.height),
            child: AnimatedKeycapCap(
              motion: layered.motion,
              decoration: face,
              walls: keycapWalls(theme, theme.controlHeight, strength),
              child: Align(
                alignment: layered.alignment ?? Alignment.center,
                child: keycapLegend(
                  context,
                  layered,
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 20,
                      color: layered.iconColor ?? face.legend,
                    ),
                    child: icon,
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

/// A tall button with two texts, for a start page: the [legend] at the top, and
/// a [subLegend], such as a number, at the bottom.
///
/// ```dart
/// KeycapLegendKey(icon: const Icon(LucideIcons.sprout), legend: const Text('Garden'), subLegend: const Text('2'), onPressed: openGarden)
/// ```
class KeycapLegendKey extends StatelessWidget {
  /// A tall button with [legend] and [subLegend].
  const KeycapLegendKey({
    super.key,
    required this.legend,
    required this.onPressed,
    this.icon,
    this.subLegend,
    this.semanticLabel,
    this.modifier = false,
    this.style,
    this.focusNode,
  });

  /// The main text, usually a [Text].
  final Widget legend;

  /// A second text, at the bottom.
  final Widget? subLegend;

  /// An icon before the main text.
  final Widget? icon;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null reads both texts.
  final String? semanticLabel;

  /// Whether it is as dark as a [KeycapButton.modifier].
  final bool modifier;

  /// The style; it overrides [KeycapThemeData.buttonStyle].
  ///
  /// Also uses `iconSize`, `mouseCursor`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The height.
  static const double height = 76;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final backlit = !MediaQuery.highContrastOf(context);
    return RawButton(
      mouseCursor: keycapCursor([style, theme.buttonStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel:
          semanticLabel ??
          [?keycapTextOf(legend), ?keycapTextOf(subLegend)].join(', '),
      excludeSemantics: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.buttonStyle], states);
        var face = keycapKeyDecoration(
          theme,
          modifier ? KeycapKind.modifier : KeycapKind.alpha,
          states,
          backlit: backlit,
        );
        face = layered.on(face, theme.shapeScheme.corners);
        // Two lines of words: the key grows by both as text grows, and by a
        // second line of the legend where one can't hold it.
        final h =
            KeycapMetrics.grown(
              context,
              layered.minimumSize?.height ?? height,
              theme.textTheme.label,
            ) +
            KeycapMetrics.grown(context, 0, theme.textTheme.figure);
        final label = theme.textTheme.label;
        final line =
            MediaQuery.textScalerOf(context).scale(label.fontSize!) *
            (label.height ?? 1);
        // The glyph grows with the legend's words beside it.
        final glyph = MediaQuery.textScalerOf(context)
            .scale(layered.iconSize ?? 18);
        return RawTapTargetPadding(
          minSize: layered.tapTargetSize,
          child: ConstrainedBox(
            constraints: keycapConstraints(layered, minHeight: h),
            child: AnimatedKeycapCap(
              motion: layered.motion,
              decoration: face,
              walls: keycapWalls(theme, theme.controlHeight),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsetsDirectional.fromSTEB(
                      KeycapSpacing.medium,
                      KeycapSpacing.small,
                      KeycapSpacing.medium,
                      KeycapSpacing.small,
                    ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      // The icon stands on the legend's first line, however
                      // many lines the legend takes.
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (icon != null) ...[
                          SizedBox(
                            height: math.max(glyph, line),
                            child: Center(
                              child: IconTheme.merge(
                                data: IconThemeData(
                                  size: glyph,
                                  color: face.legend,
                                ),
                                child: icon!,
                              ),
                            ),
                          ),
                          const SizedBox(width: KeycapSpacing.small),
                        ],
                        Expanded(
                          child: keycapText(
                            legend,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.label
                                .merge(layered.textStyle)
                                .copyWith(color: face.legend),
                          ),
                        ),
                      ],
                    ),
                    if (subLegend != null) ...[
                      // The value stands clear of the legend, however many
                      // lines the legend takes.
                      const SizedBox(height: KeycapSpacing.small),
                      keycapText(
                        subLegend!,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        // A quarter of the way to the key's top: quieter than
                        // the legend, still clear on the key in dark mode.
                        style: theme.textTheme.figure.copyWith(
                          color: Color.lerp(face.legend, face.top, 0.25),
                        ),
                      ),
                    ],
                  ],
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
      ..add(DiagnosticsProperty<Widget>('legend', legend))
      ..add(
        DiagnosticsProperty<Widget>('subLegend', subLegend, defaultValue: null),
      );
  }
}

/// A keyboard shortcut, shown as small keys, such as in a menu or in settings.
///
/// ```dart
/// const KeycapShortcut(keys: [Text('Ctrl'), Text('N')], semanticLabel: 'Control N')
/// ```
class KeycapShortcut extends StatelessWidget {
  /// A shortcut with [keys].
  const KeycapShortcut({
    super.key,
    required this.keys,
    required this.semanticLabel,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.kbdStyle]. It is for each key.
  final KeycapStyle? style;

  /// The label of each key, in the order in which they are pressed; usually a
  /// [Text].
  final List<Widget> keys;

  /// The shortcut as a text for a screen reader.
  final String semanticLabel;

  /// The height of a key.
  static const double height = 26;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final face = layered.on(
      keycapKeyDecoration(
        theme,
        KeycapKind.alpha,
        const {},
        radius: keycapSmallCorner(theme, height, .2),
      ),
      theme.shapeScheme.corners,
      RawCorner.extraSmall,
    );
    final own = KeycapMetrics.grown(context, height, theme.textTheme.legend);
    final key = keycapControlSize(layered, Size(own, own));
    final tall = key.height;
    final walls = keycapWalls(theme, tall);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, k) in keys.indexed) ...[
            if (i > 0) const SizedBox(width: KeycapMetrics.keyGap),
            ConstrainedBox(
              constraints: keycapConstraints(layered, minWidth: key.width),
              child: SizedBox(
                height: tall,
                child: KeycapCap(
                  decoration: face,
                  walls: walls,
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: KeycapSpacing.small,
                        ),
                    child: Center(
                      widthFactor: 1,
                      child: keycapText(
                        k,
                        maxLines: 1,
                        style: theme.textTheme.legend
                            .merge(layered.textStyle)
                            .copyWith(
                              color: face.legend,
                              letterSpacing:
                                  layered.textStyle?.letterSpacing ?? 0.2,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('keys', keys.length));
  }
}

/// A link, as underlined text.
///
/// ```dart
/// KeycapLink(onPressed: openHelp, child: const Text('How sync works'))
/// ```
class KeycapLink extends StatelessWidget {
  /// A link with [child] as its text.
  const KeycapLink({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
    this.focusNode,
    this.semanticLabel,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The text, usually a [Text].
  final Widget child;

  /// The style; it overrides [KeycapThemeData.linkStyle]. Uses only
  /// `foregroundColor`, `padding`, `textStyle`, `iconSize`, `mouseCursor` and
  /// `tapTargetSize`.
  final KeycapStyle? style;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The name for a screen reader; [child] when null. Set it when the text
  /// isn't clear alone, such as "Change your name" for "Change".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    // Set in a paragraph (a WidgetSpan), it is a run of its words: the paragraph scales it with the reader's text size,
    // and it stands no taller than the line, where a target of its own would open a gap.
    final inLine =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      mouseCursor: keycapCursor([style, theme.linkStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      role: RawButtonRole.link,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.linkStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final rest = disabled
            ? c.textDisabled
            : layered.foregroundColor ?? c.accentText;
        final down = Color.lerp(rest, c.textMuted, 0.6)!;
        final focused = states.contains(WidgetState.focused);
        final pressed = states.contains(WidgetState.pressed);
        final room =
            layered.padding(Directionality.of(context)) ??
            (inLine
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(
                    horizontal: KeycapSpacing.tight,
                    vertical: KeycapSpacing.tight / 2,
                  ));
        final words = KeycapSpringValue(
          value: focused ? 1 : 0,
          spring: KeycapTheme.of(context).motion.colour,
          spatial: false,
          // The keyboard's focus: the backlight under the link's words.
          builder: (context, f, child) => CustomPaint(
            painter: KeycapLegendLight(
              keycapFocusLight(c).withValues(alpha: f.clamp(0.0, 1.0)),
              inset: room,
            ),
            child: child,
          ),
          child: Padding(
            padding: room,
            child: KeycapSpringValue(
              value: pressed && !disabled ? 1 : 0,
              spring: KeycapTheme.of(context).motion.colour,
              spatial: false,
              builder: (context, t, _) {
                final color = Color.lerp(rest, down, t.clamp(0.0, 1.0))!;
                return DefaultTextStyle.merge(
                  style: theme.textTheme.body
                      .merge(layered.textStyle)
                      .copyWith(
                        color: color,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                        decorationColor: color.withValues(
                          alpha: color.a * 0.55,
                        ),
                        decorationThickness: 1.5,
                      ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: color,
                      size: MediaQuery.textScalerOf(context)
                          .scale(layered.iconSize ?? 16),
                    ),
                    child: child,
                  ),
                );
              },
            ),
          ),
        );
        return inLine
            ? words
            : RawTapTargetPadding(minSize: layered.tapTargetSize, child: words);
      },
    );
    return inLine ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
    );
  }
}

/// A key of the keyboard, shown in a text or a menu, such as Esc.
/// [KeycapKbd.shortcut] shows a whole shortcut, with the names that the keys
/// have on the user's platform.
///
/// ```dart
/// KeycapKbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyN, control: true))
/// ```
class KeycapKbd extends StatelessWidget {
  /// A key with [label].
  const KeycapKbd(
    Widget this.label, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : shortcut = null;

  /// The keys of [shortcut].
  const KeycapKbd.shortcut(
    this.shortcut, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : label = null;

  /// The style of its keys; see [KeycapShortcut.style].
  final KeycapStyle? style;

  /// The text on the key.
  final Widget? label;

  /// The shortcut; null for a single key.
  final MenuSerializableShortcut? shortcut;

  /// The name for a screen reader; null reads the keys.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final keys = shortcut == null
        ? [label!]
        : [
            for (final k in rawShortcutKeys(
              context,
              shortcut!,
              appleSymbols: false,
            ))
              Text(k),
          ];
    final words =
        semanticLabel ??
        (shortcut == null
            ? keycapTextOf(label) ?? ''
            : rawShortcutLabel(context, shortcut!, appleSymbols: false));
    return KeycapShortcut(keys: keys, semanticLabel: words, style: style);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Widget>('label', label, defaultValue: null),
    );
  }
}

/// How the colours of a button change while it is pressed or disabled, for
/// [KeycapButton.styleFrom].
///
/// ```dart
/// RawStyle.from(backgroundColor: teal, tones: const KeycapStateTones())
/// ```
class KeycapStateTones extends RawStateTones {
  /// The changes that Keycap's buttons use.
  const KeycapStateTones();

  static Color _faded(Color color, double factor) =>
      color.withValues(alpha: color.a * factor);

  @override
  Color fill(Color base, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return _faded(base, 0.45);
    if (states.contains(WidgetState.pressed)) {
      return Color.lerp(base, const Color(0xFF000000), 0.035)!;
    }
    return base;
  }

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ? _faded(base, 0.38) : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}

/// Whether [child] is a button with a border or a background: at the end of a
/// field it is then as far from the end as from the top. Not exported.
bool keycapHasFace(Widget? child) => switch (child) {
  KeycapButton(:final _kind) => _kind != _ButtonKind.text,
  KeycapIconButton() => true,
  _ => false,
};
