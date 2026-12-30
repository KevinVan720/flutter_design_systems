// Comic's floating action button, button group, toggle group and split button on ui_core's behaviour, and a
// keyboard key. Each is built from Comic's own parts: the button's surface, the segmented control's track, the
// menu's panel.
import 'package:flutter/foundation.dart';

import 'component_themes.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/track.dart';

import 'press.dart';
import 'raised.dart';
import 'styled.dart';
import 'theme.dart';
import 'parts/cap_label.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/menu_rows.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/glyph_box.dart';
import 'parts/glyph.dart';

/// A button of a [ComicButtonGroup].
@immutable
class ComicButtonGroupItem {
  /// A button [label] that calls [onPressed]; null disables it.
  const ComicButtonGroupItem(
    this.label, {
    this.labelWidget,
    this.icon,
    this.onPressed,
    this.iconOnly = false,
    this.selected,
  });

  /// The label as a widget, shown in place of [label]. A screen reader still
  /// reads [label].
  final Widget? labelWidget;

  /// The label.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Called when pressed; null disables this button.
  final VoidCallback? onPressed;

  /// Whether only the [icon] shows.
  final bool iconOnly;

  /// Whether the button stays down: true or false for one that toggles, null
  /// for a plain button.
  final bool? selected;
}

/// Related buttons in one group, such as the tools of an editor.
///
/// The group is one Tab stop. The arrow keys, Home and End move between its
/// buttons. For one choice of several use a [ComicToggleGroup].
///
/// ```dart
/// ComicButtonGroup(semanticLabel: 'Text', items: [ComicButtonGroupItem('Copy', onPressed: copy), ComicButtonGroupItem('Paste', onPressed: paste)])
/// ```
class ComicButtonGroup extends StatelessWidget {
  /// A group of [items].
  const ComicButtonGroup({
    super.key,
    this.style,
    required this.items,
    this.semanticLabel,
  });

  /// Its style, over [ComicComponentThemes.segmentedButtonStyle].
  ///
  /// Doesn't use `foregroundColor` and `padding`. Also uses `tapTargetSize`.
  final ComicStyle? style;

  /// The buttons.
  final List<ComicButtonGroupItem> items;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [style, t.components.segmentedButtonStyle],
      {
        if (items.isNotEmpty && items.every((item) => item.onPressed == null))
          WidgetState.disabled,
      },
    );
    final rim = comicBorderSide(t, look, c.darkModeLine);
    final outer = comicPartShape(t, look, RawCorner.extraSmall);
    final inner = ComicTrack.cellShape(outer, rim);
    return comicSized(
      look,
      RawToolbar(
        semanticLabel: semanticLabel,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ComicTrack(
            shape: outer,
            side: rim,
            fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
            equal: false,
            cells: [
              for (final item in items)
                ComicPressable(
                  look: look,
                  semanticLabel: item.label,
                  onPressed: item.onPressed,
                  selected: item.selected,
                  tint: false,
                  ring: false,
                  sink: false,
                  builder: (context, states) {
                    // On: the toggle group's chosen fill.
                    final on = item.selected ?? false;
                    final lit = comicStyleOf(
                      [style, t.components.segmentedButtonStyle],
                      const {WidgetState.selected},
                    );
                    return ComicTrackCell(
                      states: states.difference({WidgetState.selected}),
                      shape: inner,
                      side: comicDisabledRowSide(t, look.at(states)),
                      fill: on ? (lit.backgroundColor ?? c.caption) : null,
                      // Its icon keeps its size before the room beside it.
                      leastPadding: ComicSpace.close,
                      child: _words(
                        context,
                        t,
                        item.label,
                        item.icon,
                        item.iconOnly,
                        on ? c.onCaption : (c.dark ? c.text : c.onPaper),
                        shown: item.labelWidget,
                        textStyle: look.textStyle,
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicButtonGroupItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

Widget _words(
  BuildContext context,
  ComicThemeData t,
  String label,
  Widget? icon,
  bool iconOnly,
  Color ink, {
  Widget? shown,
  TextStyle? textStyle,
}) {
  final text = comicDisplayFor(
    label,
    t.type.button,
    locale: Localizations.maybeLocaleOf(context),
  ).merge(textStyle).copyWith(color: ink);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ComicGlyphBox(icon, size: 18, color: ink),
      if (icon != null && !iconOnly) const SizedBox(width: ComicSpace.close),
      if (!iconOnly || icon == null)
        ComicCapLabel(
          child: comicText(
            shown ?? Text(label),
            text,
            maxLines: 1,
            softWrap: false,
          ),
        ),
    ],
  );
}

/// Buttons that stay on, in one group. One can be on, or several with
/// [multiSelectionEnabled].
///
/// ```dart
/// ComicToggleGroup<String>(semanticLabel: 'Style', values: const ['Bold', 'Italic'], selected: on, multiSelectionEnabled: true, labelOf: (v) => v, onSelectionChanged: (next) => setState(() => on = next))
/// ```
class ComicToggleGroup<T> extends StatelessWidget {
  /// A group with a button for each of [values].
  const ComicToggleGroup({
    this.labelBuilder,
    super.key,
    this.style,
    required this.values,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.iconOf,
    this.iconOnly = false,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.isEnabled,
    this.semanticLabel,
  });

  /// Its style, over [ComicComponentThemes.segmentedButtonStyle].
  ///
  /// Doesn't use `foregroundColor` and `padding`.
  final ComicStyle? style;

  /// Builds a label as a widget, in place of the text of [labelOf]. A screen
  /// reader still reads that text.
  final Widget Function(BuildContext context, T value)? labelBuilder;

  /// All values, in order.
  final List<T> values;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// The label of a value.
  final String Function(T value) labelOf;

  /// The icon of a value; null for none.
  final Widget? Function(T value)? iconOf;

  /// Whether only the icons show.
  final bool iconOnly;

  /// Whether several can be on; false allows one.
  final bool multiSelectionEnabled;

  /// Whether all of them can be off.
  final bool emptySelectionAllowed;

  /// Whether a value can be chosen; null for all.
  final bool Function(T value)? isEnabled;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [style, t.components.segmentedButtonStyle],
      {if (onSelectionChanged == null) WidgetState.disabled},
    );
    final rim = comicBorderSide(t, look, c.darkModeLine);
    final outer = comicPartShape(t, look, RawCorner.extraSmall);
    final inner = ComicTrack.cellShape(outer, rim);
    final lit = comicStyleOf(
      [style, t.components.segmentedButtonStyle],
      const {WidgetState.selected},
    );
    return comicSized(
      look,
      RawSegmentedButton<T>(
        options: values,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: multiSelectionEnabled,
        emptySelectionAllowed: emptySelectionAllowed,
        isEnabled: isEnabled,
        labelOf: labelOf,
        semanticLabel: semanticLabel,
        // The trough sizes each cell (a field's height, its words' width) and the face fills it: ui_core's own least
        // size would centre the face loose in the cell, its chosen fill a marker behind the word.
        minimumSize: Size.zero,
        layoutBuilder: (context, items) => Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ComicTrack(
            shape: outer,
            side: rim,
            fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
            cells: items,
          ),
        ),
        itemBuilder: (context, value, states) {
          final on = states.contains(WidgetState.selected);
          final ink = on ? c.onCaption : (c.dark ? c.text : c.onPaper);
          final face = ComicTrackCell(
            states: states.difference({WidgetState.selected}),
            shape: inner,
            side: comicDisabledRowSide(t, look.at(states)),
            fill: on ? (lit.backgroundColor ?? c.caption) : null,
            child: _words(
              context,
              t,
              labelOf(value),
              iconOf?.call(value),
              iconOnly,
              ink,
              shown: labelBuilder?.call(context, value),
              textStyle: look.textStyle,
            ),
          );
          return ComicScreened(
            on: states.contains(WidgetState.disabled),
            child: face,
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<T>('values', values))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T value)>.has(
          'labelBuilder',
          labelBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Widget? Function(T value)>.has('iconOf', iconOf))
      ..add(
        FlagProperty(
          'iconOnly',
          value: iconOnly,
          ifTrue: 'iconOnly',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiple',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'allowEmpty',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// An action in the menu of a [ComicSplitButton].
@immutable
class ComicSplitAction {
  /// An entry with [label].
  const ComicSplitAction(
    this.label, {
    required this.onPressed,
    this.labelWidget,
    this.leading,
  });

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// An icon before the label.
  final Widget? leading;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;
}

/// A button for the main action, joined to a narrow one that opens a menu with
/// more [actions].
///
/// ```dart
/// ComicSplitButton(Text('Save'), onPressed: save, actions: [ComicSplitAction('Save as copy', onPressed: copy)])
/// ```
class ComicSplitButton extends StatelessWidget {
  /// A split button with [label].
  const ComicSplitButton(
    this.label, {
    super.key,
    this.style,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
  });

  /// Its style, over [ComicComponentThemes.splitButtonStyle], then
  /// [ComicComponentThemes.filledButtonStyle].
  final ComicStyle? style;

  /// The label.
  final Widget label;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<ComicSplitAction> actions;

  /// The menu button's name for a screen reader.
  final String? menuLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [style, t.components.splitButtonStyle, t.components.filledButtonStyle],
      {if (onPressed == null) WidgetState.disabled},
    );
    final outer = comicPartShape(t, look, RawCorner.small);
    final rim = comicFilledBorderSide(t, look, c.darkModeLine);
    final inner = comicInsetShape(outer, rim.width + 3);
    final side = t.density.height(48);
    // Taller as its words grow with the reader's text size, as an act is.
    final height = RawControlBox.grownHeight(context, side, t.type.body);
    return comicSized(
      look,
      RawSplitButton(
        label: (comicTextOf(label) ?? ''),
        onPressed: onPressed,
        menuLabel:
            menuLabel ??
            RawWidgetsLocalizations.of(context).splitButtonMenuLabel,
        actions: [
          if (actions.any((a) => a.onPressed != null))
            for (final a in actions)
              RawSplitAction(
                label: a.label,
                labelWidget: a.labelWidget,
                leading: a.leading,
                onPressed: a.onPressed,
              ),
        ],
        // The act's two halves stand on one print (law 4), as the act does.
        layoutBuilder: (context, main, toggle) => ComicPlated(
          down: false,
          shape: outer,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? c.primary,
              shape: outer.copyWith(side: rim),
            ),
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(child: main),
                  Container(width: rim.width, color: rim.color),
                  toggle,
                ],
              ),
            ),
          ),
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, :isOpen) = details;
          final ink = look.foregroundColor ?? c.onPrimary;
          final face = ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(height, comicTargetOf(context)),
              minWidth: math.max(side - 4, comicTargetOf(context)),
            ),
            child: Padding(
              padding: EdgeInsets.all(rim.width + 3),
              child: ComicHighlight(
                states: states,
                shape: inner,
                tintColor: ink,
                // A half pops on the act face, where its words were written.
                ringGap: look.backgroundColor ?? c.primary,
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: part == RawSplitPart.main ? 13 : 6,
                      ),
                  child: Center(
                    widthFactor: 1,
                    child: part == RawSplitPart.main
                        ? ComicCapLabel(
                            child: comicText(
                              label,
                              t.type.button
                                  .merge(look.textStyle)
                                  .copyWith(color: ink),
                              // A second line where one can't hold them, as
                              // an act's words take.
                              textAlign: TextAlign.center,
                              maxLines: 2,
                            ),
                          )
                        : ComicGlyph(
                            isOpen ? RawGlyph.collapse : RawGlyph.expand,
                            size: 20,
                            color: ink,
                          ),
                  ),
                ),
              ),
            ),
          );
          return ComicScreened(
            on: states.contains(WidgetState.disabled),
            child: face,
          );
        },
        itemBuilder: (context, action, states) => comicMenuRow(
          states,
          (states) => ComicMenuRowBox(
            states: states,
            label: action.labelWidget ?? Text(action.label),
            icon: comicIconColumn(action.leading, [
              for (final other in actions) other.leading,
            ]),
          ),
        ),
        surfaceBuilder: (context, info, items) =>
            comicRaisedSurface(context, info.animation, info.maxSize, items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<ComicSplitAction>('actions', actions))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null));
  }
}

/// The surface of a menu around [items]. It scrolls when they are higher than
/// [maxSize].
Widget comicRaisedSurface(
  BuildContext context,
  Animation<double> presence,
  Size maxSize,
  List<Widget> items, {
  double width = 320,
}) => AnimatedBuilder(
  // Drawn, not faded (law 6): the panel pops in from .92 at full ink and is gone the moment it has closed.
  animation: presence,
  builder: (context, child) => presence.isDismissed
      ? const SizedBox.shrink()
      : Transform.scale(
          scale: .92 + .08 * Curves.easeOutBack.transform(presence.value),
          alignment: Alignment.topCenter,
          child: child,
        ),
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: maxSize.height,
      maxWidth: math.min(width, maxSize.width),
    ),
    child: ComicRaisedFrame(
      child: SingleChildScrollView(
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  ),
);

/// One key or several, such as Ctrl and K, beside a menu entry or in a help
/// text.
///
/// ```dart
/// ComicKbd(const ['Ctrl', 'K'])
/// ```
class ComicKbd extends StatelessWidget {
  /// The [keys] that are pressed together.
  const ComicKbd(this.keys, {super.key, this.style}) : shortcut = null;

  /// Its style, over [ComicComponentThemes.tagStyle].
  final ComicStyle? style;

  /// The keys of [shortcut], in the platform's order and with their names in
  /// the app's language.
  const ComicKbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    super.key,
    this.style,
  }) : keys = const [];

  /// The keys, in order; empty for [ComicKbd.shortcut].
  final List<String> keys;

  /// The shortcut of [ComicKbd.shortcut]; null when there are [keys].
  final MenuSerializableShortcut? shortcut;

  /// The keys of [shortcut] as a text, such as "Ctrl+N", for a menu entry or a
  /// command.
  ///
  /// ```dart
  /// RawMenuEntry(label: 'New', shortcut: ComicKbd.labelOf(context, const SingleActivator(LogicalKeyboardKey.keyN, control: true)))
  /// ```
  static String labelOf(
    BuildContext context,
    MenuSerializableShortcut shortcut,
  ) => _enterInWords(
    context,
    rawShortcutLabel(context, shortcut, appleSymbols: false),
  );

  // Off Apple's platforms ui_core writes Enter as ↵ even with its symbols off; Comic's faces draw no ↵, so Enter is
  // the reader's word there too, as it is on a Mac.
  static String _enterInWords(BuildContext context, String keys) => keys
      .replaceAll('↵', RawWidgetsLocalizations.of(context).keyboardKeyEnter);

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.tagStyle], const {});
    final keys = switch (shortcut) {
      null => this.keys,
      final shortcut => [
        for (final key in rawShortcutKeys(
          context,
          shortcut,
          appleSymbols: false,
        ))
          _enterInWords(context, key),
      ],
    };
    final words = comicTextStyle(
      t.type.text(13, 1.1, weight: FontWeight.w700, color: c.text),
      look,
    );
    // The cap stands on its edge: the same shape in the line's colour, two pixels taller, drawn under it (the look draws
    // no shadow). The line is the dark issue's cream in dark mode, as a field's contour is, so a cap reads on the black
    // ground.
    Widget cap(String key) => DecoratedBox(
      decoration: ShapeDecoration(
        color: c.darkModeLine,
        shape: comicShapeOr(look, t.shapes.small, t, RawCorner.small),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: ComicSpace.fine),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? c.card,
            // The contour every part is drawn with: a 1.5 cap would read thinner than its neighbours.
            shape: comicShapeOr(look, t.shapes.small, t, RawCorner.small)
                .copyWith(
                  side:
                      look.side ??
                      BorderSide(
                        color: look.sideColor ?? c.darkModeLine,
                        width: t.borderWidth(2),
                      ),
                ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: ComicSpace.close,
                    vertical: ComicSpace.nib,
                  ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: ComicCapLabel(
                  child: Text(key, maxLines: 1, softWrap: false, style: words),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return comicSized(
      look,
      Semantics(
        label: keys.join(' plus '),
        excludeSemantics: true,
        // A shortcut keeps the order its keys are held in a right-to-left app too: Ctrl + K, never K + Ctrl.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < keys.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ComicSpace.tight,
                    ),
                    // In ink, as the caps' letters are.
                    child: Text('+', style: words),
                  ),
                cap(keys[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      );
  }
}
