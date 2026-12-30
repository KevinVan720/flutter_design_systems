import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/selection.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'choices.dart';
import 'common.dart';
import 'field.dart';
import 'inputs.dart';
import 'kit.dart';

/// The height of a row of joined buttons.
double _rowHeight(BuildContext context, RawStyleOf look) =>
    heightOf(context, look, 40) +
    math.max(0, MediaQuery.textScalerOf(context).scale(20) - 20);

/// Where the lines between [n] buttons are. There is none beside a button in
/// [bare], and there are four at most.
List<double> _grooves(int n, bool Function(int visual) bare) => [
  for (var i = 1; i < math.min(n, 5); i++)
    if (!bare(i - 1) && !bare(i)) i / n,
];

/// A [group] of width [w], which scrolls sideways where the space is narrower.
Widget _fit(BoxConstraints box, double w, Widget group) =>
    !box.hasBoundedWidth || w <= box.maxWidth + 0.5
    ? group
    : AtLeastWide(minWidth: w, overhang: 1, child: group);

/// The space that an icon takes before a label, with the gap after it.
double iconRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(20) + 8;

/// The label and the icon of a button, in the colour [ink].
Widget _keyFace(
  BuildContext context, {
  required String label,
  required Widget? icon,
  required Color ink,
  required bool iconOnly,
  required double weight,
}) {
  final theme = PolariscopeTheme.of(context);
  final glyph = icon == null
      ? null
      : IconTheme.merge(
          data: IconThemeData(color: ink, size: 20),
          child: icon,
        );
  if (iconOnly && glyph != null) return Center(child: glyph);
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (glyph != null) ...[glyph, const Gap(8)],
      Flexible(
        child: ReliefText(
          label,
          style: theme.textTheme.label.copyWith(
            color: ink,
            fontVariations: [FontVariation.weight(weight)],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

/// A button of a [PolariscopeButtonGroup].
///
/// {@category Actions}
@immutable
class PolariscopeButtonGroupItem {
  /// A button with [label] that calls [onPressed].
  const PolariscopeButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// The label. With [PolariscopeButtonGroup.iconsOnly] only a screen reader
  /// reads it.
  final String label;

  /// Called when pressed; null disables this button.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// A few related buttons in one piece.
///
/// ```dart
/// PolariscopeButtonGroup(
///   items: [
///     PolariscopeButtonGroupItem(label: 'Copy', onPressed: copy),
///     PolariscopeButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class PolariscopeButtonGroup extends StatefulWidget {
  /// A group of [items].
  const PolariscopeButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons, in order. Up to five have lines between them.
  final List<PolariscopeButtonGroupItem> items;

  /// Whether buttons with an icon show only the icon.
  final bool iconsOnly;

  /// Whether it fills the available width; when false, every button is as wide
  /// as the longest label needs.
  final bool expanded;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.buttonGroupStyle].
  ///
  /// Uses `foregroundColor`, `textStyle`, `borderRadius` and `minimumSize`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  State<PolariscopeButtonGroup> createState() => _ButtonGroupState();
}

class _ButtonGroupState extends State<PolariscopeButtonGroup>
    with KeyStates<PolariscopeButtonGroup> {
  @override
  void didUpdateWidget(PolariscopeButtonGroup old) {
    super.didUpdateWidget(old);
    trimKeys(widget.items.length);
  }

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, PolariscopeTheme.of(context).buttonGroupStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final items = widget.items;
    final n = items.length;
    final enabled = items.any((i) => i.onPressed != null);
    final look = RawStyleOf([widget.style, theme.buttonGroupStyle], const {});
    final h = _rowHeight(context, look);
    final icons = widget.iconsOnly;
    final key = icons
        ? h + 4
        : widestLabel(
            context,
            items.map((i) => i.label),
            theme.textTheme.label,
            36 + (items.any((i) => i.icon != null) ? iconRoom(context) : 0),
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = widget.expanded && constraints.hasBoundedWidth
              ? math.max(constraints.maxWidth, key * n)
              : key * n;
          final kw = w / n;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          Rect at(int i) =>
              Rect.fromLTWH(rtl ? w - (i + 1) * kw : i * kw, 0, kw, h);
          final focused = focusedKey;
          return _fit(
            constraints,
            w,
            FocusWithin(
              builder: (context, keyboard) => SizedBox(
                width: w,
                height: h,
                child: Moulding(
                  kind: PolariscopeButtonGroup,
                  mould: Mould(
                    ground: enabled ? groundOf(context) : c.annealed,
                    radius: theme.shapes.control,
                    annealed: !enabled,
                    grooves: _grooves(n, (_) => false),
                  ),
                  pressed: pressedKey != null,
                  focused: keyboard && focused != null,
                  focusBox: focused == null ? null : at(focused),
                  enabled: enabled,
                  child: Row(
                    children: [
                      for (final (i, item) in items.indexed)
                        Expanded(
                          child: RawButton(
                            onPressed: item.onPressed,
                            semanticLabel: icons && item.icon != null
                                ? item.label
                                : null,
                            excludeSemantics: icons && item.icon != null,
                            builder: (context, states, _) {
                              reportKey(i, states);
                              final off = disabledIn(states);
                              return SizedBox.expand(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: icons ? 4 : 12,
                                  ),
                                  child: focusedItemFace(
                                    context,
                                    focusedIn(states),
                                    _keyFace(
                                      context,
                                      label: item.label,
                                      icon: item.icon,
                                      ink: off ? c.annealedInk : c.ink,
                                      iconOnly: icons,
                                      weight: 560,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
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
}

/// An option of a [PolariscopeToggleGroup].
typedef PolariscopeToggleGroupOption<T> = PolariscopeToggleOption<T>;

/// Buttons in one piece that are switched on and off.
///
/// Any number can be on, or one with [multiSelectionEnabled] false.
///
/// ```dart
/// PolariscopeToggleGroup<String>(
///   options: const [
///     PolariscopeToggleOption(value: 'b', label: 'Bold'),
///     PolariscopeToggleOption(value: 'i', label: 'Italic'),
///   ],
///   selected: styles,
///   onSelectionChanged: (next) => setState(() => styles = next),
/// )
/// ```
///
/// {@category Actions}
class PolariscopeToggleGroup<T> extends StatefulWidget {
  /// A group of [options] with those in [selected] on.
  const PolariscopeToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order. Up to five have lines between them.
  final List<PolariscopeToggleOption<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on; false allows one.
  final bool multiSelectionEnabled;

  /// Whether all of them can be off.
  final bool emptySelectionAllowed;

  /// Whether options with an icon show only the icon. A screen reader still
  /// reads the label.
  final bool iconsOnly;

  /// Whether it fills the available width; when false, every button is as wide
  /// as the longest label needs.
  final bool expanded;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.toggleGroupStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the buttons that are on.
  final PolariscopeStyle? style;

  @override
  State<PolariscopeToggleGroup<T>> createState() => _ToggleGroupState<T>();
}

class _ToggleGroupState<T> extends State<PolariscopeToggleGroup<T>>
    with KeyStates<PolariscopeToggleGroup<T>> {
  @override
  void didUpdateWidget(PolariscopeToggleGroup<T> old) {
    super.didUpdateWidget(old);
    trimKeys(widget.options.length);
  }

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, PolariscopeTheme.of(context).toggleGroupStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final options = widget.options;
    final n = options.length;
    final enabled = widget.onSelectionChanged != null;
    final look = RawStyleOf([widget.style, theme.toggleGroupStyle], const {});
    final h = _rowHeight(context, look);
    final icons = widget.iconsOnly;
    final radius = theme.shapes.control;
    final key = icons
        ? h + 4
        : widestLabel(
            context,
            options.map((o) => o.label),
            theme.textTheme.label.copyWith(
              fontVariations: const [FontVariation.weight(600)],
            ),
            36 + (options.any((o) => o.icon != null) ? iconRoom(context) : 0),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = widget.expanded && constraints.hasBoundedWidth
            ? math.max(constraints.maxWidth, key * n)
            : key * n;
        final kw = w / n;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        Rect at(int i) =>
            Rect.fromLTWH(rtl ? w - (i + 1) * kw : i * kw, 0, kw, h);
        bool on(int i) => enabled && widget.selected.contains(options[i].value);
        final focused = focusedKey;
        return _fit(
          constraints,
          w,
          FocusWithin(
            builder: (context, keyboard) => SizedBox(
              width: w,
              height: h,
              child: Moulding(
                kind: PolariscopeToggleGroup,
                mould: Mould(
                  ground: enabled ? groundOf(context) : c.annealed,
                  radius: radius,
                  annealed: !enabled,
                  grooves: _grooves(n, (v) => on(rtl ? n - 1 - v : v)),
                ),
                pressed: pressedKey != null,
                focused: keyboard && focused != null,
                focusBox: focused == null ? null : at(focused),
                enabled: enabled,
                child: Stack(
                  children: [
                    for (var i = 0; i < n; i++)
                      if (on(i) && options[i].enabled)
                        Positioned.fromRect(
                          rect: at(i),
                          child: SelectionPrint(radius: radius),
                        ),
                    RawSegmentedButton<T>(
                      options: [for (final o in options) o.value],
                      selected: widget.selected,
                      onSelectionChanged: widget.onSelectionChanged,
                      multiSelectionEnabled: widget.multiSelectionEnabled,
                      emptySelectionAllowed: widget.emptySelectionAllowed,
                      isEnabled: (v) =>
                          options.firstWhere((o) => o.value == v).enabled,
                      labelOf: (v) =>
                          options.firstWhere((o) => o.value == v).label,
                      semanticLabel: widget.semanticLabel,
                      minimumSize: Size.zero,
                      layoutBuilder: (context, items) => Row(
                        children: [
                          for (final item in items) Expanded(child: item),
                        ],
                      ),
                      itemBuilder: (context, value, states) {
                        final i = options.indexWhere((o) => o.value == value);
                        final o = options[i];
                        reportKey(i, states);
                        final selected = states.contains(WidgetState.selected);
                        final off = disabledIn(states) || !o.enabled;
                        final printed = selected && !off;
                        final ink = off
                            ? c.annealedInk
                            : printed
                            ? c.onKey
                            : c.inkSoft;
                        Widget face = _keyFace(
                          context,
                          label: o.label,
                          icon: o.icon,
                          ink: ink,
                          iconOnly: icons,
                          weight: selected ? 600 : 520,
                        );
                        if (printed) {
                          face = Relief(
                            ground: c.key,
                            printed: true,
                            child: face,
                          );
                        } else {
                          face = focusedItemFace(
                            context,
                            focusedIn(states),
                            face,
                          );
                        }
                        return SizedBox.expand(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: icons ? 4 : 12,
                            ),
                            child: face,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// An action in the menu of a [PolariscopeSplitButton].
typedef PolariscopeSplitAction = RawSplitAction;

/// A button for the main action, joined to a small one that opens a menu with
/// related actions.
///
/// ```dart
/// PolariscopeSplitButton(
///   label: 'Save',
///   onPressed: save,
///   actions: [
///     PolariscopeSplitAction(label: 'Save as copy', onPressed: saveCopy),
///   ],
/// )
/// ```
///
/// {@category Actions}
class PolariscopeSplitButton extends StatefulWidget {
  /// A split button of clear plastic.
  const PolariscopeSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = false;

  /// A split button in the colour of main buttons, for the most important
  /// action of a page.
  const PolariscopeSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
  }) : _primary = true;

  final bool _primary;

  /// The label.
  final String label;

  /// Called when the button is pressed; null disables it, but not the menu.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<PolariscopeSplitAction> actions;

  /// An icon before the label.
  final Widget? icon;

  /// The name of the menu button for a screen reader.
  final String? menuLabel;

  /// Its style, over [PolariscopeThemeData.splitButtonStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of a [PolariscopeSplitButton.primary].
  final PolariscopeStyle? style;

  @override
  State<PolariscopeSplitButton> createState() => _SplitButtonState();
}

class _SplitButtonState extends State<PolariscopeSplitButton>
    with KeyStates<PolariscopeSplitButton> {
  @override
  Widget build(BuildContext context) => dressed(
    context,
    [widget.style, PolariscopeTheme.of(context).splitButtonStyle],
    _build,
    oneInk: true,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style, theme.splitButtonStyle], const {});
    final h = _rowHeight(context, look);
    final radius = theme.shapes.control;
    final toggle = h;
    final main = widestLabel(
      context,
      [widget.label],
      theme.textTheme.label.copyWith(
        fontVariations: const [FontVariation.weight(580)],
      ),
      36 + (widget.icon != null ? iconRoom(context) : 0),
    );
    final enabled =
        widget.onPressed != null ||
        widget.actions.any((a) => a.onPressed != null);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawSplitButton(
      label: widget.label,
      onPressed: widget.onPressed,
      actions: widget.actions,
      menuLabel: widget.menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(align: RawPopoverAlign.end, gap: 6),
      layoutBuilder: (context, mainKey, toggleKey) => LayoutBuilder(
        builder: (context, constraints) {
          final w = main + toggle;
          final mw = w - toggle;
          final mainRect = Rect.fromLTWH(rtl ? toggle : 0, 0, mw, h);
          final toggleRect = Rect.fromLTWH(rtl ? 0 : mw, 0, toggle, h);
          final focused = focusedKey;
          final open = openKey != null;
          final printed = widget._primary && enabled;
          return _fit(
            constraints,
            w,
            FocusWithin(
              builder: (context, keyboard) => SizedBox(
                width: w,
                height: h,
                child: Moulding(
                  kind: PolariscopeSplitButton,
                  mould: Mould(
                    ground: enabled ? groundOf(context) : c.annealed,
                    radius: radius,
                    annealed: !enabled,
                    grooves: [(rtl ? toggle : mw) / w],
                  ),
                  pressed: pressedKey != null,
                  focused: (keyboard && focused != null) || open,
                  focusBox: open
                      ? toggleRect
                      : focused == null
                      ? null
                      : (focused == 0 ? mainRect : toggleRect),
                  enabled: enabled,
                  child: Stack(
                    children: [
                      if (printed) ...[
                        if (widget.onPressed != null)
                          Positioned.fromRect(
                            rect: mainRect,
                            child: SelectionPrint(radius: radius),
                          ),
                        Positioned.fromRect(
                          rect: toggleRect,
                          child: SelectionPrint(radius: radius),
                        ),
                      ],
                      Positioned.fromRect(rect: mainRect, child: mainKey),
                      Positioned.fromRect(rect: toggleRect, child: toggleKey),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      buttonBuilder: (context, details) {
        final isMain = details.part == RawSplitPart.main;
        reportKey(isMain ? 0 : 1, {
          ...details.states,
          if (!isMain && details.isOpen) WidgetState.selected,
        });
        final off = disabledIn(details.states);
        final printed = widget._primary && !off;
        final ink = off ? c.annealedInk : (printed ? c.onKey : c.ink);
        Widget face = isMain
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: _keyFace(
                  context,
                  label: widget.label,
                  icon: widget.icon,
                  ink: ink,
                  iconOnly: false,
                  weight: 580,
                ),
              )
            : Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: ink, size: 20),
                  child: theme.glyphs.build(
                    context,
                    details.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                  ),
                ),
              );
        if (printed) {
          face = Relief(ground: c.key, printed: true, child: face);
        } else {
          face = focusedItemFace(context, focusedIn(details.states), face);
        }
        return SizedBox.expand(child: face);
      },
      itemBuilder: (context, action, states) => PolariscopeMenuItem(
        label: action.label,
        states: states,
        icon: action.leading,
      ),
      surfaceBuilder: (context, info, items) => AppContent(
        child: PolariscopeMenuSurface(
          animation: info.animation,
          child: Padding(
            padding: const EdgeInsets.all(6),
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
  }
}

/// A text that opens another page or a website.
///
/// ```dart
/// PolariscopeLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class PolariscopeLink extends StatelessWidget {
  /// A link with [child].
  const PolariscopeLink({
    super.key,
    required this.onPressed,
    required this.child,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The text.
  final Widget child;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.linkStyle].
  ///
  /// Uses `foregroundColor`, `textStyle` and `mouseCursor`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, PolariscopeTheme.of(context).linkStyle], _build);

  Widget _build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    mouseCursor: cursorOf([style, PolariscopeTheme.of(context).linkStyle]),
    role: RawButtonRole.link,
    builder: (context, states, _) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final off = disabledIn(states);
      final hovered = states.contains(WidgetState.hovered);
      final ink = off ? c.inkFaint : c.ink;
      final style = theme.textTheme.body.copyWith(
        color: ink,
        fontVariations: const [FontVariation.weight(540)],
        decoration: TextDecoration.underline,
        // With an accent, the underline is printed in its ink; the words
        // keep the page's, for their contrast.
        decorationColor: off
            ? c.inkFaint
            : !theme.dye.isClear
            ? c.key
            : (hovered ? c.ink : c.inkSoft),
        decorationThickness: hovered ? 2 : 1.4,
      );
      return RawTapTargetPadding(
        child: Moulding(
          kind: PolariscopeLink,
          // No moulding stress and no edge: words on the page until touched.
          // Off, it takes no load and shows nothing of the plastic.
          mould: Mould(
            ground: groundOf(context),
            radius: cornerOf(PolariscopeTheme.of(context), 6),
            residual: 0,
          ),
          pressed: pressedIn(states),
          focused: focusedIn(states),
          enabled: !off,
          core: 9,
          // Its plastic keeps clear of the words, whose halo stays inside it.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            child: relieved(child, style),
          ),
        ),
      );
    },
  );
}

/// A question with several checkboxes.
///
/// With [selectAllLabel], a checkbox above them checks all of them.
///
/// ```dart
/// PolariscopeCheckboxGroup<String>(
///   legendText: 'Remind me by',
///   options: const ['Mail', 'Text'],
///   labelOf: (v) => v,
///   value: channels,
///   onChanged: (next) => setState(() => channels = next),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeCheckboxGroup<T> extends StatelessWidget {
  /// A group with a checkbox for each of [options].
  const PolariscopeCheckboxGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// Returns the label of an option.
  final String Function(T value) labelOf;

  /// The checked options.
  final Set<T> value;

  /// Called with the checked options; null disables all of them.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be checked; null for all.
  final bool Function(T value)? isEnabled;

  /// The question above the options.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether at least one must be checked. A screen reader reads it with
  /// [legendText].
  final bool required;

  /// The label of a checkbox above the options that checks all of them; null
  /// shows none.
  final String? selectAllLabel;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// Its style, over [PolariscopeThemeData.checkboxGroupStyle].
  ///
  /// Uses `foregroundColor`, `textStyle` and `backgroundColor`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the checked boxes.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).checkboxGroupStyle,
  ], _build);

  Widget _build(BuildContext context) => Fieldset(
    legendText: legendText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      onChanged: onChanged,
      isEnabled: isEnabled,
      semanticLabel: legendText == null ? selectAllLabel : null,
      builder: (context, group) {
        final boxes = [
          for (final item in group.items)
            PolariscopeCheckbox(
              value: item.checked,
              onChanged: item.onChanged,
              isError: group.isError,
              label: Text(labelOf(item.value)),
            ),
        ];
        final laid = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: boxes,
              )
            : Wrap(spacing: 16, children: boxes);
        final all = selectAllLabel;
        if (all == null) return laid;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PolariscopeCheckbox(
              value: group.allChecked,
              tristate: true,
              onChanged: group.onAllChanged,
              isError: group.isError,
              label: Text(all),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 28),
              child: laid,
            ),
          ],
        );
      },
    ),
  );
}

/// A question with several radio buttons, of which one can be chosen.
///
/// Tab goes to the group once, and the arrow keys change the choice.
///
/// ```dart
/// PolariscopeRadioGroup<String>(
///   legendText: 'Round to',
///   options: const ['5 min', '15 min', '30 min'],
///   labelOf: (v) => v,
///   groupValue: rounding,
///   onChanged: (v) => setState(() => rounding = v),
/// )
/// ```
///
/// {@category Inputs}
class PolariscopeRadioGroup<T> extends StatelessWidget {
  /// A group with a radio button for each of [options].
  const PolariscopeRadioGroup({
    super.key,
    required this.options,
    required this.labelOf,
    required this.groupValue,
    required this.onChanged,
    this.isEnabled,
    this.legendText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.direction = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The chosen option; null for none.
  final T? groupValue;

  /// Called with the new value; null disables all of them.
  final ValueChanged<T>? onChanged;

  /// Whether an option can be chosen; null for all.
  final bool Function(T value)? isEnabled;

  /// The question above the options.
  final String? legendText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether one must be chosen. A screen reader reads it with [legendText].
  final bool required;

  /// Whether the options are below each other or side by side.
  final Axis direction;

  /// The name for a screen reader, when there is no [legendText].
  final String? semanticLabel;

  /// Its style, over [PolariscopeThemeData.radioGroupStyle].
  ///
  /// Uses `foregroundColor`, `textStyle` and `backgroundColor`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the dots.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).radioGroupStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final change = onChanged;
    final radios = [
      for (final o in options)
        PolariscopeRadio<T>(
          key: ObjectKey(o),
          value: o,
          enabled: change != null && (isEnabled?.call(o) ?? true),
          label: Text(labelOf(o)),
        ),
    ];
    final laid = direction == Axis.vertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: radios,
          )
        : Wrap(spacing: 16, children: radios);
    final name = legendText == null ? semanticLabel : null;
    return Fieldset(
      legendText: legendText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: change != null,
      child: RadioGroup<T>(
        groupValue: groupValue,
        onChanged: (v) {
          if (v != null && v != groupValue) change?.call(v);
        },
        child: RawRadioGroupTraversal<T>(
          child: name == null ? laid : Semantics(label: name, child: laid),
        ),
      ),
    );
  }
}
