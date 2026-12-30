/// Sketch's other buttons: a button group, a button with a menu, a link, and the keys of a keyboard shortcut.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'icons.dart';
import 'parts/words.dart';
import 'parts/hand_clip.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'theme.dart';

/// One button in a [SketchButtonGroup].
///
/// {@category Forms}
@immutable
class SketchButtonGroupItem {
  /// A button with [label] that calls [onPressed].
  const SketchButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// The label; with [SketchButtonGroup.iconsOnly], the name for a screen reader.
  final String label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// Related buttons side by side in one outline, such as a toolbar. If there are too many for the width, the group
/// scrolls.
///
/// ```dart
/// SketchButtonGroup(items: [SketchButtonGroupItem(label: 'Copy', onPressed: copy), SketchButtonGroupItem(label: 'Share', onPressed: share)])
/// ```
///
/// {@category Forms}
class SketchButtonGroup extends StatelessWidget {
  /// A group of [items].
  const SketchButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The buttons, in order.
  final List<SketchButtonGroupItem> items;

  /// Whether the buttons show only their icons. A button without an icon still shows its label.
  final bool iconsOnly;

  /// The style; it overrides [SketchThemeData.buttonGroupStyle] and [SketchThemeData.buttonStyle].
  ///
  /// Doesn't use `motion`, `backgroundBuilder` and `foregroundBuilder`. Also
  /// uses `tapTargetSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.buttonGroupStyle, theme.buttonStyle];
    final layered = RawStyleOf(layers, const {});
    final height = sketchGrownHeight(context, theme.controlHeight);
    final box = Size(160, height);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        fill: c.surface,
        edge: c.pencil,
        stroke: theme.stroke,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: box,
    );
    final side = layered.side;
    final rule = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor ?? c.pencil;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SketchFrame(
        seed: sketchSeed(items.map((i) => i.label).join()),
        decoration: ink,
        child: Padding(
          padding: EdgeInsets.all(ink.stroke / 2 + 1),
          child: SketchHandClip(
            seed: sketchSeed(items.map((i) => i.label).join()) ^ 0x636c,
            radii: ink.radii,
            shape: ink.shape,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: SketchRule(
                            color: rule,
                            width: 1,
                            side: AxisDirection.left,
                            seed: i,
                            child: const SizedBox(width: 1),
                          ),
                        ),
                      _GroupKey(
                        item: item,
                        iconOnly: iconsOnly && item.icon != null,
                        height: height,
                        layers: layers,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

class _GroupKey extends StatelessWidget {
  const _GroupKey({
    required this.item,
    required this.iconOnly,
    required this.height,
    required this.layers,
  });

  final SketchButtonGroupItem item;
  final bool iconOnly;
  final double height;
  final List<RawStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed,
      semanticLabel: iconOnly ? item.label : null,
      excludeSemantics: iconOnly,
      mouseCursor: sketchCursor(layers),
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final ink = layered.foregroundColor ?? (off ? c.disabledText : c.text);
        final glyph = off ? ink : layered.iconColor ?? ink;
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        final key = ConstrainedBox(
          constraints: sketchConstraints(
            layered,
            minHeight: height - 4,
            minWidth: iconOnly ? 40 : 56,
          ),
          child: ColoredBox(
            color: wash ?? const Color(0x00000000),
            child: Padding(
              padding: sketchPadding(
                layered,
                context,
                EdgeInsets.symmetric(
                  horizontal: iconOnly
                      ? 8
                      : 16 + theme.density.paddingDelta / 2,
                ),
              ),
              child: Center(
                widthFactor: 1,
                child: SketchScribble(
                  shown: states.contains(WidgetState.focused),
                  seed: sketchSeed('group${item.label}'),
                  gap: 0.5,
                  band: 3,
                  child: iconOnly
                      ? sketchIconAt(
                          item.icon!,
                          size: layered.iconSize ?? 20,
                          color: glyph,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (item.icon != null) ...[
                              sketchIconAt(
                                item.icon!,
                                size: layered.iconSize ?? 18,
                                color: glyph,
                              ),
                              const SizedBox(width: SketchSpacing.small),
                            ],
                            RawCapCenter(
                              capHeightFactor:
                                  theme.textTheme.handCapHeightFactor,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: theme.textTheme.label
                                    .copyWith(color: ink)
                                    .merge(layered.textStyle),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: key)
            : sketchTarget(layered, key);
      },
    );
  }
}

/// An action in the menu of a [SketchSplitButton].
///
/// {@category Forms}
typedef SketchSplitAction = RawSplitAction;

/// A button with a second, narrow one beside it that opens a menu with related [actions].
///
/// ```dart
/// SketchSplitButton(label: const Text('Save'), onPressed: save, actions: [SketchSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
///
/// {@category Forms}
class SketchSplitButton extends StatelessWidget {
  /// A button with an outline and a menu.
  const SketchSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// A button filled with the accent colour and a menu, for the main action of a screen.
  const SketchSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  }) : _primary = true;

  final bool _primary;

  /// The label of the first button.
  final Widget label;

  /// The name of the first button for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// Called when the first button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<SketchSplitAction> actions;

  /// The name of the menu's button for a screen reader.
  final String? menuLabel;

  /// The style; it overrides [SketchThemeData.splitButtonStyle]. It also overrides [SketchThemeData.primaryButtonStyle]
  /// or [SketchThemeData.buttonStyle].
  ///
  /// Doesn't use `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`. Also uses `tapTargetSize`.
  final SketchStyle? style;

  /// The style of the menu, as [SketchMenu.style]; it overrides [SketchThemeData.menuStyle].
  final SketchStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final themed = _primary ? theme.primaryButtonStyle : theme.buttonStyle;
    final layers = [style, theme.splitButtonStyle, themed];
    final layered = RawStyleOf(layers, const {});
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    final height = sketchGrownHeight(context, theme.controlHeight);
    final box = Size(140, height);
    final words = layered.foregroundColor ?? (_primary ? c.onAccent : c.text);
    final ink = sketchDecoration(
      theme,
      layered,
      SketchDecoration(
        fill: _primary ? c.accent : c.surface,
        edge: _primary ? c.accent : c.pencil,
        stroke: theme.stroke,
        emphasis: _primary ? 1 : 0,
        radii: theme.radiiFor(const RawCorners.all(RawCorner.small), box),
      ),
      corners: const RawCorners.all(RawCorner.small),
      size: box,
    );
    final pen = layered.side;
    final rule = pen?.style == BorderStyle.none
        ? const Color(0x00000000)
        : pen?.color ?? layered.sideColor ?? (_primary ? c.onAccent : c.pencil);
    final said = sketchStringOf(label);
    final seed = sketchSeed('split$said');
    return SketchFrame(
      seed: seed,
      decoration: ink,
      child: RawSplitButton(
        label: semanticLabel ?? said ?? '',
        onPressed: onPressed,
        actions: actions,
        menuLabel: menuLabel,
        minimumSize: Size(40, height),
        // Each part's wash ends at the button's drawn line.
        layoutBuilder: (context, main, toggle) => SketchHandClip(
          seed: seed,
          radii: ink.radii,
          shape: ink.shape,
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(child: main),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: SketchRule(
                    color: rule,
                    side: AxisDirection.left,
                    seed: 0x7370,
                    child: const SizedBox(width: 1.2),
                  ),
                ),
                toggle,
              ],
            ),
          ),
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
          final main = part == RawSplitPart.main;
          final given = {...states, if (!main && open) WidgetState.selected};
          final layered = RawStyleOf(layers, given);
          final off = states.contains(WidgetState.disabled);
          final ink = off
              ? (_primary ? c.onAccent : c.disabledText)
              : layered.foregroundColor ?? words;
          final wash =
              layered.overlayColor?.resolve(given) ??
              (off
                  ? null
                  : states.contains(WidgetState.pressed) || (!main && open)
                  ? (_primary
                        ? c.onAccent.withValues(alpha: 0.18)
                        : c.pressOverlay)
                  : states.contains(WidgetState.hovered)
                  ? (_primary
                        ? c.onAccent.withValues(alpha: 0.1)
                        : c.hoverOverlay)
                  : null);
          final room = EdgeInsets.symmetric(horizontal: main ? 18 : 8);
          final face = ConstrainedBox(
            constraints: sketchConstraints(
              layered,
              minHeight: height,
              minWidth: 40,
            ),
            child: ColoredBox(
              color: wash ?? const Color(0x00000000),
              child: Padding(
                padding: main ? sketchPadding(layered, context, room) : room,
                child: Center(
                  widthFactor: 1,
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed('split$said$main'),
                    color: _primary ? c.onAccent : null,
                    gap: 0.5,
                    band: 3,
                    child: main
                        ? RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.handCapHeightFactor,
                            child: sketchSlotText(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.label
                                  .copyWith(color: ink)
                                  .merge(layered.textStyle),
                            ),
                          )
                        : AnimatedRotation(
                            turns: open ? 0.5 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: sketchGlyph(
                              context,
                              RawGlyph.dropdown,
                              size: layered.iconSize ?? 18,
                              color: off ? ink : layered.iconColor ?? ink,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          );
          return layered.tapTargetSize == null
              ? RawTapTargetPadding(child: face)
              : sketchTarget(layered, face);
        },
        itemBuilder: (context, action, states) => SketchMenuRow(
          styles: menu,
          label: action.label,
          enabled: !states.contains(WidgetState.disabled),
          highlighted:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered),
        ),
        surfaceBuilder: (context, info, items) => SketchPanelReveal(
          animation: info.animation,
          child: ConstrainedBox(
            constraints: sketchConstraints(
              panel,
              minWidth: sketchMenuMinWidth,
              maxWidth: sketchMenuMaxWidth,
            ),
            child: IntrinsicWidth(
              child: SketchPanel(
                style: panel,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', sketchStringOf(label)))
      ..add(FlagProperty('primary', value: _primary, ifTrue: 'primary'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link, as underlined text.
///
/// ```dart
/// SketchLink(const Text('Forgot your password?'), onPressed: recover)
/// ```
///
/// {@category Forms}
class SketchLink extends StatelessWidget {
  /// A link with [label].
  const SketchLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text, usually a [Text].
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [SketchThemeData.linkStyle] and [SketchThemeData.textButtonStyle]. `side` and `sideColor`
  /// are for the line below the text. Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and `shadows`.
  ///
  /// Doesn't use `iconColor`, `minimumSize`, `iconSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`. Also uses `tapTargetSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.linkStyle, theme.textButtonStyle];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.link,
      mouseCursor: sketchCursor(layers),
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final ink =
            layered.foregroundColor ?? (off ? c.disabledText : c.accent);
        final pen = layered.side;
        final wash =
            layered.overlayColor?.resolve(states) ??
            (off
                ? null
                : states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null);
        final face = ColoredBox(
          color: wash ?? const Color(0x00000000),
          child: Padding(
            padding: sketchPadding(
              layered,
              context,
              const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            ),
            child: SketchScribble(
              shown: focused,
              seed: sketchSeed('link${sketchStringOf(label)}'),
              // Underlined by hand: one pencil stroke under the words.
              child: CustomPaint(
                foregroundPainter: off || focused
                    ? null
                    : _UnderlinePainter(
                        color: pen?.style == BorderStyle.none
                            ? const Color(0x00000000)
                            : pen?.color ?? layered.sideColor ?? ink,
                        width: pen?.width ?? 1.2,
                        seed: sketchSeed('link${sketchStringOf(label)}'),
                        roughness: theme.effects.line,
                      ),
                child: sketchSlotText(
                  label,
                  style: theme.textTheme.body
                      .copyWith(color: ink)
                      .merge(layered.textStyle),
                ),
              ),
            ),
          ),
        );
        return layered.tapTargetSize == null
            ? RawTapTargetPadding(child: face)
            : sketchTarget(layered, face);
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', sketchStringOf(label)))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

// A link's underline: one stroke a little under the words' baseline,
// running a hair past each end.
class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.color,
    required this.seed,
    required this.roughness,
    this.width = 1.2,
  });

  final Color color;
  final int seed;
  final double roughness;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - math.max(2.0, size.height * 0.14);
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed ^ 0x756c),
      Offset(0.5, y),
      Offset(size.width - 0.5, y + 0.4 * roughness),
      1.2 * roughness,
      1.2 * roughness,
    );
    SketchPencil.ink(
      canvas,
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color ||
      old.seed != seed ||
      old.roughness != roughness ||
      old.width != width;
}

/// A key of the keyboard, such as ⌘ or Esc, to show a shortcut in a menu or a help text.
///
/// ```dart
/// const Row(children: [SketchKbd(Text('⌘')), SizedBox(width: 4), SketchKbd(Text('K'))])
/// ```
///
/// {@category Forms}
class SketchKbd extends StatelessWidget {
  /// A key with [label].
  const SketchKbd(this.label, {super.key, this.semanticLabel, this.style});

  /// What is on the key, usually a [Text].
  final Widget label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.kbdStyle]. Doesn't use `overlayColor`. The key is at least 26 wide and
  /// high by default.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `mouseCursor`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = sketchStringOf(label);
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final side = layered.side;
    return Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: sketchConstraints(layered, minWidth: 26, minHeight: 26),
        child: SketchRule(
          color: side?.style == BorderStyle.none
              ? const Color(0x00000000)
              : side?.color ?? layered.sideColor ?? c.pencil,
          width: 2.2,
          seed: sketchSeed('kbd$words'),
          child: SketchFrame(
            seed: sketchSeed('cap$words'),
            decoration: sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                fill: c.surface,
                edge: c.pencil,
                stroke: 1.2,
                wobbleScale: 0.6,
                radii: theme.radiiFor(
                  const RawCorners.all(RawCorner.extraSmall),
                  const Size.square(26),
                ),
              ),
              corners: const RawCorners.all(RawCorner.extraSmall),
              size: const Size.square(26),
            ),
            child: Padding(
              padding: sketchPadding(
                layered,
                context,
                const EdgeInsets.fromLTRB(7, 3, 7, 5),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: sketchSlotText(
                  label,
                  style: theme.textTheme.bodySmall
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(layered.textStyle)
                      .copyWith(color: layered.foregroundColor ?? c.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('label', sketchStringOf(label)));
  }
}
