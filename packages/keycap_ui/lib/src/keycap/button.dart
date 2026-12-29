/// Keycap's buttons: keys. [KeycapButton] is a light alpha key (a neutral
/// action), [KeycapButton.modifier] a darker one (a secondary action),
/// [KeycapButton.accent] the one coloured key (the screen's main action),
/// [KeycapButton.text] a legend printed on the case with no cap under it.
/// [KeycapIconButton] is a square key with a glyph for a legend.
/// [KeycapLink] is text printed in the accent's colour that goes somewhere;
/// [KeycapKbd] a small cap naming a key on the keyboard.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/spring_value.dart';
import 'theme.dart';

enum _ButtonKind { alpha, modifier, accent, text }

/// A key that does something when pressed: it travels down onto its switch
/// and comes back up. Each kind has its own constructor and its own
/// component theme on [KeycapThemeData], as Material's buttons do.
///
/// [isDestructiveAction] makes it a key that destroys: on a page, the
/// legend reads in the danger colour and the key stays quiet; as
/// [KeycapButton.accent] in a dialog that confirms the loss, the whole key
/// is moulded in the danger plastic.
///
/// ```dart
/// KeycapButton.accent(onPressed: save, child: const Text('Save note'))
/// ```
class KeycapButton extends StatelessWidget {
  /// A light alpha key: a neutral action.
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

  /// A darker modifier key: a secondary action beside the main one.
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

  /// The one coloured key: the screen's main action. With
  /// [isDestructiveAction], the danger key that confirms a loss.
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

  /// A legend printed on the case, with no cap: the least of a screen's
  /// actions.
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

  /// A style from plain colours and sizes, its states toned the way a
  /// key's are ([KeycapStateTones]): pressed, the surface sinks a shade; a key
  /// lights nothing on hover; disabled, the surface and its text fade. Any slot
  /// left null keeps the key's own.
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

  /// Called when the key is pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Called when the key is held.
  final VoidCallback? onLongPress;

  /// The legend: usually a `Text`, one line, or two where the key is narrower
  /// than it is (three in large text), and an ellipsis past them.
  final Widget child;

  /// A glyph before the legend.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// Overrides for this key, over its component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final KeycapStyle? style;

  /// The key's focus node.
  final FocusNode? focusNode;

  /// Whether the key takes focus when it first appears.
  final bool autofocus;

  /// What a screen reader says, when the legend is not enough.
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
        final height = KeycapMetrics.grown(
          context,
          layered.minimumSize?.height ?? keycapHeight(theme, strength),
          theme.textTheme.label,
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
          height:
              keycapConstraints(layered).maxHeight - walls.back - walls.front,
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
    this.height = double.infinity,
  });

  final Widget? icon;
  final double iconSize;
  final TextStyle textStyle;
  final Color color;
  // How high the face under the words is, when they stand in its middle.
  final double face;
  // The most a style's own size leaves the key.
  final double height;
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
    // the large text a reader asked for. In a style's own height it takes as
    // many as that holds.
    final most = scaler.scale(16) > 20 ? 3 : 2;
    final words = DefaultTextStyle(
      style: textStyle,
      maxLines: height.isFinite ? (height / line).floor().clamp(1, most) : most,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: Padding(
        // Two lines stand clear of the key's walls. One line keeps the height it
        // had: this is the room it leaves in it.
        padding: EdgeInsets.symmetric(
          vertical: child is Text ? ((face - line) / 2).clamp(0, 6) : 0,
        ),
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

/// Keys side by side of which one leads: they have one strength, one height and
/// their words on one line, so that only the colour says which is the main one.
/// The strongest of [keys] gives all of them its own; a legend with no cap
/// keeps its place on their line.
///
/// Keycap's own rows of keys (a dialog's, a sheet's, a banner's) are such rows by
/// themselves. With one strength for every key, as by default, it changes
/// nothing.
///
/// ```dart
/// KeycapKeyLine(keys: [cancel, save], child: Row(children: [cancel, save]))
/// ```
class KeycapKeyLine extends StatelessWidget {
  /// The [keys] in [child] on one line.
  const KeycapKeyLine({super.key, required this.keys, required this.child});

  /// The keys beside each other; what isn't a [KeycapButton] or a
  /// [KeycapIconButton] is passed over.
  final Iterable<Widget?> keys;

  /// The row they stand in.
  final Widget child;

  /// The strength of the row at [context]; null outside one.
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

/// A square key with a glyph for its legend: a top bar's back key, a
/// toolbar's formatting keys. With [isSelected] it latches: it stays part way
/// down, in the modifier plastic, until pressed again.
///
/// ```dart
/// KeycapIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', isSelected: bold, onPressed: toggleBold)
/// ```
class KeycapIconButton extends StatelessWidget {
  /// A square key with [icon].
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

  /// The glyph.
  final Widget icon;

  /// What the key does, for a screen reader (and its tooltip's text).
  final String semanticLabel;

  /// Called when the key is pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Whether the key is latched down; null for a key that does not latch.
  final bool? isSelected;

  /// Whether this is the screen's main action, moulded in the accent.
  final bool accent;

  /// Overrides for this key, over [KeycapThemeData.iconButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final KeycapStyle? style;

  /// The key's focus node.
  final FocusNode? focusNode;

  /// Whether the key takes focus when it first appears.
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
            layered.minimumSize?.height ?? keycapHeight(theme, strength);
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

/// A tall key with two legends, as a keycap prints a symbol over its
/// letter: a glyph and the [legend] at its top start, a [subLegend] (a
/// count, a shortcut) at its bottom end. A home screen's way into a place.
///
/// ```dart
/// KeycapLegendKey(icon: const Icon(LucideIcons.sprout), legend: const Text('Garden'), subLegend: const Text('2'), onPressed: openGarden)
/// ```
class KeycapLegendKey extends StatelessWidget {
  /// A key with two legends.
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

  /// The main legend: a [Text], or any widget laid out as given.
  final Widget legend;

  /// The second legend, at the bottom end.
  final Widget? subLegend;

  /// A glyph before the main legend.
  final Widget? icon;

  /// Called when the key is pressed; null turns it off.
  final VoidCallback? onPressed;

  /// What a screen reader says; the legends when null.
  final String? semanticLabel;

  /// Whether it is moulded as a modifier rather than an alpha.
  final bool modifier;

  /// Overrides, over [KeycapThemeData.buttonStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  /// The key's focus node.
  final FocusNode? focusNode;

  /// The key's height.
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

/// A keyboard shortcut printed as the small keys it is pressed on: a
/// settings row's or a menu's. A screen reader hears [semanticLabel].
///
/// ```dart
/// const KeycapShortcut(keys: [Text('Ctrl'), Text('N')], semanticLabel: 'Control N')
/// ```
class KeycapShortcut extends StatelessWidget {
  /// The keys of a shortcut.
  const KeycapShortcut({
    super.key,
    required this.keys,
    required this.semanticLabel,
    this.style,
  });

  /// Overrides for each key, over [KeycapThemeData.kbdStyle], as a key's:
  /// fill (the cap's top), foreground (its legend), edge, side, shape;
  /// [RawStyle.textStyle] the legends' style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// Each key's legend, in the order they are pressed: a [Text], or any
  /// widget laid out as given.
  final List<Widget> keys;

  /// The shortcut as text.
  final String semanticLabel;

  /// A key's height.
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

/// Text that goes somewhere: printed on the case in the accent's colour and
/// underlined, with no cap under them (a link is read, then followed). It
/// dims as it is pressed and is ringed by the focus band when it holds
/// focus; a pointer over it changes nothing. A screen reader hears a link.
///
/// ```dart
/// KeycapLink(onPressed: openHelp, child: const Text('How sync works'))
/// ```
class KeycapLink extends StatelessWidget {
  /// A link reading [child].
  const KeycapLink({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
    this.focusNode,
    this.semanticLabel,
  });

  /// Follows the link; null turns it off.
  final VoidCallback? onPressed;

  /// The text: usually a `Text`.
  final Widget child;

  /// Overrides, over [KeycapThemeData.linkStyle].
  ///
  /// Reads only `foreground`, `padding`, `textStyle`, `iconSize`, `mouseCursor`
  /// and `tapTargetSize`.
  final KeycapStyle? style;

  /// The link's focus node.
  final FocusNode? focusNode;

  /// What a screen reader says, when the text is not enough.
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

/// A small cap naming a key on the keyboard: in running text ("press
/// Esc"), in a menu row, beside a command. [KeycapKbd.shortcut] prints a
/// whole shortcut as the caps it is pressed on, in this platform's terms
/// (Cmd on a Mac, Ctrl elsewhere; never a symbol the font may not hold).
///
/// ```dart
/// KeycapKbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyN, control: true))
/// ```
class KeycapKbd extends StatelessWidget {
  /// One key, named [label].
  const KeycapKbd(
    Widget this.label, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : shortcut = null;

  /// Every key of [shortcut], in the order they are pressed.
  const KeycapKbd.shortcut(
    this.shortcut, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : label = null;

  /// Overrides for its keys, as [KeycapShortcut.style].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The one key's legend.
  final Widget? label;

  /// The shortcut, for [KeycapKbd.shortcut].
  final MenuSerializableShortcut? shortcut;

  /// What a screen reader says; the legends, joined, when null.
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

/// How a key's colours move with its states, for [KeycapButton.styleFrom]:
/// pressed, the surface sinks a shade, as a key's own does when it goes down;
/// hovered and focused, the surface stays (a key lights nothing on hover, and
/// its focus is its own ring); disabled, the surface at 45 % of its alpha (a
/// key's own disabled plate is 55 % of the way to the case) and its text at
/// 38 %.
///
/// ```dart
/// RawStyle.from(backgroundColor: teal, tones: const KeycapStateTones())
/// ```
class KeycapStateTones extends RawStateTones {
  /// Keycap's tones.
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
