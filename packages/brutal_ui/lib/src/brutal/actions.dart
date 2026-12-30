/// [BrutalButtonGroup], several buttons in one strip; [BrutalToggleGroup],
/// buttons that stay on; [BrutalLink], a link; and [BrutalKbd], the keys of a
/// shortcut.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// A button of a [BrutalButtonGroup], with a label, an icon or both.
@immutable
class BrutalButtonGroupItem {
  /// A button that calls [onPressed]; null disables it.
  const BrutalButtonGroupItem({
    required this.onPressed,
    this.label,
    this.icon,
    this.tooltip,
    this.selected,
  }) : assert(label != null || icon != null, 'Give the cell words or a glyph');

  /// Called on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// The label.
  final Widget? label;

  /// The icon, before the label.
  final Widget? icon;

  /// The name for a screen reader of a button without a label.
  final String? tooltip;

  /// Whether a button that can be on or off is on; it then has the colours
  /// turned over. Null for an ordinary button.
  final bool? selected;
}

/// Several buttons in one raised strip with a hard shadow, as a toolbar.
///
/// A pressed button, and one that is on ([BrutalButtonGroupItem.selected]), has
/// the colours turned over. In a narrow place the strip scrolls. Its text grows
/// with the user's text size, up to twice its size.
///
/// The Tab key goes to the strip as a whole, to the button that was used last;
/// Left, Right, Home and End move between the buttons.
///
/// ```dart
/// BrutalButtonGroup(semanticLabel: 'Ticket', items: [BrutalButtonGroupItem(label: Text('Print'), icon: const Icon(LucideIcons.printer), onPressed: printTicket), BrutalButtonGroupItem(label: Text('Share'), icon: const Icon(LucideIcons.share2), onPressed: share)])
/// ```
class BrutalButtonGroup extends StatelessWidget {
  /// A strip with the buttons [items].
  const BrutalButtonGroup({
    super.key,
    required this.items,
    this.semanticLabel,
    this.style,
  });

  /// The buttons, from the start to the end.
  final List<BrutalButtonGroupItem> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.buttonGroupStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` and the height of `minimumSize` for
  /// the strip, and `foregroundColor`, `padding`, `textStyle` and `iconSize`
  /// for its buttons. Also uses `mouseCursor` and `tapTargetSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.buttonGroupStyle];
    final strip = RawStyleOf(layers, const {});
    // The strip's height, and its width as long as its cells, as its
    // style's sizes hold them.
    final grown = brutalGrownHeight(
      context,
      strip.minimumSize?.height ?? theme.controlHeight,
    );
    final box = strip.boxOf(BoxConstraints.tightFor(height: grown));
    final height = box.constrainHeight(grown);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: RawToolbar(
        semanticLabel: semanticLabel,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: box.copyWith(minHeight: height, maxHeight: height),
            child: BrutalSurface(
              // A held cell's ink takes the strip's corners.
              clipBehavior: Clip.antiAlias,
              decoration: strip.form(
                BrutalSurfaceDecoration(
                  fill: strip.backgroundColor ?? c.surface,
                  border:
                      strip.side?.color ?? strip.sideColor ?? theme.ruleColor,
                  foreground: c.foreground,
                  shadow: theme.shadowColor,
                ),
              ),
              // Too wide for its room (at large text), the cells scroll inside
              // the frame.
              // No scrollbar over the cells, as over a strip of tabs.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, item) in items.indexed) ...[
                        if (i > 0)
                          SizedBox(
                            width: theme.borderWidth,
                            child: ColoredBox(
                              color:
                                  strip.side?.color ??
                                  strip.sideColor ??
                                  theme.ruleColor,
                            ),
                          ),
                        _cell(context, theme, item, height, layers),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // How far its words grow with the reader's text.
  static const double _maxTextScale = 2;

  Widget _cell(
    BuildContext context,
    BrutalThemeData theme,
    BrutalButtonGroupItem item,
    double h,
    List<BrutalStyle?> layers,
  ) {
    final c = theme.colors;
    return brutalTapTarget(
      context,
      RawStyleOf(layers, const {}),
      child: RawButton(
        mouseCursor: brutalCursor(layers),
        onPressed: item.onPressed,
        selected: item.selected ?? false,
        semanticSelected: item.selected,
        semanticLabel: brutalTextOf(item.label) ?? item.tooltip,
        excludeSemantics:
            item.label == null || brutalTextOf(item.label) != null,
        builder: (context, states, _) {
          final layered = RawStyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final on = states.contains(WidgetState.selected);
          final lit = on || states.contains(WidgetState.pressed);
          final words =
              layered.foregroundColor ??
              (disabled
                  ? (on ? c.surface : c.disabled)
                  : lit
                  ? c.paper
                  : c.foreground);
          return ConstrainedBox(
            constraints: BoxConstraints(minWidth: h - 2 * theme.borderWidth),
            child: AnimatedBrutalSurface(
              motion: BrutalTheme.of(context).motion.color,
              decoration: layered.formCell(
                context,
                BrutalSurfaceDecoration(
                  fill: lit
                      ? (disabled ? c.disabled : c.foreground)
                      : c.foreground.withValues(alpha: 0),
                  border: c.foreground.withValues(alpha: 0),
                  foreground: words,
                  borderWidth: 0,
                ),
              ),
              builder: (context, words) => BrutalCellMark(
                states,
                focus: lit ? c.paper : c.foreground,
                ink: words,
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: item.label == null
                            ? 0
                            : BrutalSpacing.regular +
                                  theme.density.paddingDelta,
                      ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (item.icon != null)
                        BrutalGlyphSlot(
                          item.icon!,
                          size: layered.iconSize ?? 20,
                          color: words,
                        ),
                      if (item.icon != null && item.label != null)
                        const SizedBox(width: BrutalSpacing.small),
                      if (item.label != null)
                        brutalSlot(
                          item.label!,
                          layered.text(
                            theme.textTheme.label.copyWith(color: words),
                          ),
                          (w, s) => RawCapCenter(
                            capHeightFactor: BrutalTheme.of(context)
                                .capHeightFactor,
                            child: Text(w, maxLines: 1, style: s),
                          ),
                          maxLines: 1,
                        ),
                    ],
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
    properties.add(IntProperty('items', items.length));
  }
}

/// Buttons in a flat strip that stay on when they are pressed. One that is on
/// has the colours turned over.
///
/// Several can be on, or only one with [multiSelectionEnabled] false. With
/// [iconOf] each button shows an icon only, and [labelOf] is its name for a
/// screen reader. The arrow keys move along the strip.
///
/// ```dart
/// BrutalToggleGroup<String>(options: const ['bold', 'italic', 'underline'], selected: styles, onSelectionChanged: (next) => setState(() => styles = next), labelOf: (s) => s, iconOf: (s) => Icon(icons[s]!))
/// ```
class BrutalToggleGroup<T> extends StatelessWidget {
  /// A strip with a button for each of [options].
  const BrutalToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.iconOf,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.semanticLabel,
    this.style,
  });

  /// The values, from the start to the end.
  final List<T> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the new values when a button is pressed; null disables the
  /// strip.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The label of a value, or its name for a screen reader with [iconOf].
  final String Function(T value) labelOf;

  /// The icon of a value, shown instead of its label; null shows the labels.
  final Widget Function(T value)? iconOf;

  /// Whether several values can be on.
  final bool multiSelectionEnabled;

  /// Whether all values can be off.
  final bool emptySelectionAllowed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.toggleGroupStyle].
  ///
  /// Uses `backgroundColor`, `sideColor` and the height of `minimumSize` for
  /// the strip, and `foregroundColor`, `padding`, `textStyle` and `iconSize`
  /// for its buttons.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final enabled = onSelectionChanged != null;
    final layers = [style, theme.toggleGroupStyle];
    final strip = RawStyleOf(layers, {if (!enabled) WidgetState.disabled});
    final rule = strip.ruleColor(c) ?? (enabled ? c.foreground : c.disabled);
    // The strip's height, and its width as long as its cells, as its
    // style's sizes hold them.
    final grown = brutalGrownHeight(
      context,
      strip.minimumSize?.height ?? theme.controlHeight,
    );
    final box = strip.boxOf(BoxConstraints.tightFor(height: grown));
    final height = box.constrainHeight(grown);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: box.copyWith(minHeight: height, maxHeight: height),
        child: BrutalSurface(
          // An on cell's ink takes the strip's corners.
          clipBehavior: Clip.antiAlias,
          decoration: strip.form(
            BrutalSurfaceDecoration(
              fill: strip.backgroundColor ?? c.surface,
              border: rule,
              foreground: c.foreground,
            ),
          ),
          child: RawSegmentedButton<T>(
            options: options,
            selected: selected,
            onSelectionChanged: onSelectionChanged,
            multiSelectionEnabled: multiSelectionEnabled,
            emptySelectionAllowed: emptySelectionAllowed,
            labelOf: labelOf,
            semanticLabel: semanticLabel,
            minimumSize: Size.zero,
            // Too wide for its room (at large text), the cells scroll inside
            // the frame.
            // No scrollbar over the cells, as over a strip of tabs.
            layoutBuilder: (context, items) => ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        SizedBox(
                          width: theme.borderWidth,
                          child: ColoredBox(color: rule),
                        ),
                      item,
                    ],
                  ],
                ),
              ),
            ),
            itemBuilder: (context, value, states) {
              final layered = RawStyleOf(layers, states);
              final disabled = states.contains(WidgetState.disabled);
              final on = states.contains(WidgetState.selected);
              final lit = on || states.contains(WidgetState.pressed);
              final words =
                  layered.foregroundColor ??
                  (disabled
                      ? (on ? c.surface : c.disabled)
                      : lit
                      ? c.paper
                      : c.foreground);
              final icon = iconOf?.call(value);
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: height - 2 * theme.borderWidth,
                ),
                child: AnimatedBrutalSurface(
                  motion: BrutalTheme.of(context).motion.color,
                  decoration: layered.formCell(
                    context,
                    BrutalSurfaceDecoration(
                      fill: lit
                          ? (disabled ? c.disabled : c.foreground)
                          : c.foreground.withValues(alpha: 0),
                      border: c.foreground.withValues(alpha: 0),
                      foreground: words,
                      borderWidth: 0,
                    ),
                  ),
                  builder: (context, words) => BrutalCellMark(
                    states,
                    focus: lit ? c.paper : c.foreground,
                    ink: words,
                    child: Center(
                      widthFactor: 1,
                      child: icon != null
                          ? BrutalGlyphSlot(
                              icon,
                              size: layered.iconSize ?? 20,
                              color: words,
                            )
                          : Padding(
                              padding:
                                  layered.padding(Directionality.of(context)) ??
                                  const EdgeInsets.symmetric(
                                    horizontal: BrutalSpacing.regular,
                                  ),
                              child: RawCapCenter(
                                capHeightFactor: BrutalTheme.of(context)
                                    .capHeightFactor,
                                child: Text(
                                  labelOf(value),
                                  maxLines: 1,
                                  style: layered.text(
                                    theme.textTheme.label.copyWith(
                                      fontSize: 15,
                                      height: 20 / 15,
                                      color: words,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiple',
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: onSelectionChanged != null,
          ifFalse: 'disabled',
        ),
      );
  }
}

/// A link: underlined text in the colour of the text.
///
/// While it is pressed its colours are turned over. It can stand inside a
/// sentence, as in a `WidgetSpan`.
///
/// ```dart
/// BrutalLink(Text('Terms of sale'), onPressed: () => open(terms))
/// ```
class BrutalLink extends StatelessWidget {
  /// A link with a [label].
  const BrutalLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Called on a tap; null disables the link.
  final VoidCallback? onPressed;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [BrutalThemeData.linkStyle].
  ///
  /// Uses `foregroundColor` for the text and its line, `textStyle`,
  /// `mouseCursor` and `tapTargetSize`. Doesn't use `backgroundColor`,
  /// `sideColor`, `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    // Set in a sentence (a WidgetSpan of a paragraph), it is a run of its
    // words: the sentence scales it with the reader's text size, and it stands
    // no taller than the line, where a touch target would open a gap.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      mouseCursor: brutalCursor([style, theme.linkStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      role: RawButtonRole.link,
      semanticLabel: brutalTextOf(label),
      excludeSemantics: brutalTextOf(label) != null,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.linkStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final words =
            layered.foregroundColor ??
            (disabled
                ? c.disabled
                : pressed
                ? c.paper
                : c.foreground);
        return BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: pressed ? c.foreground : c.foreground.withValues(alpha: 0),
              border: c.foreground.withValues(alpha: 0),
              foreground: words,
              borderWidth: 0,
              focus: states.contains(WidgetState.focused)
                  ? theme.focusColorOn(pressed ? c.foreground : c.surface)
                  : c.foreground.withValues(alpha: 0),
            ),
          ),
          child: brutalSlot(
            label,
            layered.text(
              theme.textTheme.body.copyWith(
                color: words,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: words,
                // Under a pointer its rule goes heavy.
                decorationThickness:
                    theme.borderWidth * (brutalPointed(states) ? 2 : 1),
              ),
            ),
            (w, s) => Text(w, style: s),
          ),
        );
      },
    );
    return inSentence
        ? MediaQuery.withNoTextScaling(child: link)
        : brutalTapTarget(
            context,
            RawStyleOf([style, theme.linkStyle], const {}),
            child: link,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// The keys of a shortcut, each in a small raised box.
///
/// [BrutalKbd.shortcut] shows a shortcut as the platform writes it: `⇧ ⌘ N` on
/// a Mac and `Ctrl Shift N` elsewhere. The other constructor shows the [keys]
/// you give it. A screen reader reads [semanticLabel], or else the keys.
///
/// ```dart
/// const BrutalKbd.shortcut(SingleActivator(LogicalKeyboardKey.keyK, control: true))
/// ```
class BrutalKbd extends StatelessWidget {
  /// The given [keys].
  const BrutalKbd(this.keys, {super.key, this.semanticLabel, this.style})
    : activator = null;

  /// The keys of [activator], a [SingleActivator] or a [CharacterActivator], as
  /// in Flutter's menus.
  const BrutalKbd.shortcut(
    MenuSerializableShortcut this.activator, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : keys = const [];

  /// The keys in their order; empty with [BrutalKbd.shortcut].
  final List<String> keys;

  /// The shortcut whose keys are shown, with [BrutalKbd.shortcut].
  final MenuSerializableShortcut? activator;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.kbdStyle].
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final minimum = layered.minimumSize ?? const Size(28, 28);
    final activator = this.activator;
    final keys = activator == null
        ? this.keys
        : rawShortcutKeys(context, activator);
    return Semantics(
      label:
          semanticLabel ??
          (activator == null
              ? keys.join(' ')
              : rawShortcutLabel(context, activator, appleSymbols: false)),
      excludeSemantics: true,
      child: Padding(
        // The shadows' room, so a line under the caps does not run into them.
        padding: EdgeInsetsDirectional.only(
          end: theme.shadow.offset.dx.abs(),
          bottom: theme.shadow.offset.dy.abs(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, key) in keys.indexed) ...[
              if (i > 0) const SizedBox(width: BrutalSpacing.small),
              ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(
                    minWidth: minimum.width,
                    minHeight: minimum.height,
                  ),
                ),
                child: BrutalSurface(
                  decoration: layered.on(
                    BrutalSurfaceDecoration(
                      fill: c.surface,
                      border: theme.ruleColor,
                      foreground: c.foreground,
                      shadow: theme.shadowColor,
                    ),
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: BrutalSpacing.tight + 2,
                        ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: RawCapCenter(
                        capHeightFactor: BrutalTheme.of(context)
                            .capHeightFactor,
                        child: Text(
                          key,
                          maxLines: 1,
                          style: layered.text(
                            theme.textTheme.caption.copyWith(
                              letterSpacing: 0,
                              height: 16 / 12,
                              color: layered.foregroundColor,
                            ),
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
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'activator',
          activator,
          defaultValue: null,
        ),
      );
  }
}
