import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'button.dart';
import 'common.dart';
import 'joined.dart';

/// The space between the buttons of a group.
///
/// {@category Actions}
enum SpectrumGroupDensity {
  /// The buttons are apart.
  regular,

  /// The buttons are joined, with a thin line of space between them.
  compact,
}

/// What a group tells its buttons.
class SpectrumToolSpot extends InheritedWidget {
  /// The place of [child] in its group.
  const SpectrumToolSpot({
    super.key,
    required this.size,
    this.staticColor,
    this.quiet = false,
    this.emphasized = false,
    this.enabled = true,
    this.joined = false,
    this.direction = Axis.horizontal,
    this.isFirst = true,
    this.isLast = true,
    required super.child,
  });

  /// The size.
  final SpectrumSize size;

  /// White or black, for buttons on a picture.
  final SpectrumStaticColor? staticColor;

  /// Whether the buttons have a background only on hover.
  final bool quiet;

  /// Whether a button that is on has the accent colour instead of black.
  final bool emphasized;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the buttons are joined.
  final bool joined;

  /// Whether the buttons are in a row or in a column.
  final Axis direction;

  /// Whether this is the first button.
  final bool isFirst;

  /// Whether this is the last button.
  final bool isLast;

  /// The place of [context] in its group; null without a group.
  static SpectrumToolSpot? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumToolSpot>();

  /// The corners of the button: [radius] at the ends of the group, square
  /// inside it.
  BorderRadius? cornersOf(double radius, TextDirection reading) {
    if (!joined) return null;
    final start = isFirst ? Radius.circular(radius) : Radius.zero;
    final end = isLast ? Radius.circular(radius) : Radius.zero;
    return direction == Axis.vertical
        ? BorderRadius.vertical(top: start, bottom: end)
        : BorderRadiusDirectional.horizontal(
            start: start,
            end: end,
          ).resolve(reading);
  }

  @override
  bool updateShouldNotify(SpectrumToolSpot old) =>
      old.size != size ||
      old.staticColor != staticColor ||
      old.quiet != quiet ||
      old.emphasized != emphasized ||
      old.enabled != enabled ||
      old.joined != joined ||
      old.direction != direction ||
      old.isFirst != isFirst ||
      old.isLast != isLast;
}

double _gap(SpectrumGroupDensity density, SpectrumSize size) =>
    density == SpectrumGroupDensity.compact
    ? 2
    : size == SpectrumSize.xs || size == SpectrumSize.s
    ? 4
    : 8;

/// Action buttons that belong together, such as cut, copy and paste.
///
/// The Tab key reaches the group once, and the arrow keys move inside it.
///
/// ```dart
/// SpectrumActionButtonGroup(
///   semanticLabel: 'Edit',
///   density: SpectrumGroupDensity.compact,
///   children: [
///     SpectrumActionButton(onPressed: cut, child: const Text('Cut')),
///     SpectrumActionButton(onPressed: copy, child: const Text('Copy')),
///   ],
/// )
/// ```
///
/// {@category Actions}
class SpectrumActionButtonGroup extends StatelessWidget {
  /// A group of [children].
  const SpectrumActionButtonGroup({
    super.key,
    required this.children,
    this.size = SpectrumSize.m,
    this.density = SpectrumGroupDensity.regular,
    this.direction = Axis.horizontal,
    this.quiet = false,
    this.justified = false,
    this.enabled = true,
    this.staticColor,
    this.semanticLabel,
  });

  /// The buttons. One without a size or a colour takes that of the group.
  final List<Widget> children;

  /// The size.
  final SpectrumSize size;

  /// The space between the buttons.
  final SpectrumGroupDensity density;

  /// Whether the buttons are in a row or in a column.
  final Axis direction;

  /// Whether the buttons have a background only on hover.
  final bool quiet;

  /// Whether the buttons share the whole width.
  final bool justified;

  /// Whether it can be used.
  final bool enabled;

  /// White or black, for a button on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => RawToolbar(
    orientation: direction,
    semanticLabel: semanticLabel,
    child: SpectrumJoined(
      direction: direction,
      mainAxisSize: justified ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: direction == Axis.vertical
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      spacing: _gap(density, size),
      children: [
        for (final (i, child) in children.indexed)
          _shared(
            SpectrumToolSpot(
              size: size,
              staticColor: staticColor,
              quiet: quiet,
              enabled: enabled,
              joined: density == SpectrumGroupDensity.compact,
              direction: direction,
              isFirst: i == 0,
              isLast: i == children.length - 1,
              child: child,
            ),
          ),
      ],
    ).within(direction),
  );

  Widget _shared(Widget child) => justified
      ? Expanded(child: child)
      : direction == Axis.horizontal
      ? Flexible(child: child)
      : child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(EnumProperty<SpectrumGroupDensity>('density', density));
  }
}

extension on Widget {
  // Tools under each other are as wide as the widest, not as the page.
  Widget within(Axis direction) =>
      direction == Axis.vertical ? IntrinsicWidth(child: this) : this;
}

/// An option of a [SpectrumToggleButtonGroup].
///
/// {@category Actions}
@immutable
class SpectrumToggleOption<T> {
  /// An option with [label].
  const SpectrumToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label. When only the icon is shown, it is the name for a screen
  /// reader.
  final String label;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it can be selected.
  final bool enabled;
}

/// Action buttons that are on or off and belong together, such as bold, italic
/// and underline.
///
/// The Tab key reaches the group once, and the arrow keys move inside it. When
/// exactly one is always on, use a [SpectrumSegmentedControl].
///
/// ```dart
/// SpectrumToggleButtonGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     SpectrumToggleOption(value: Mark.bold, label: 'Bold'),
///     SpectrumToggleOption(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class SpectrumToggleButtonGroup<T> extends StatelessWidget {
  /// A group of [options].
  const SpectrumToggleButtonGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.size = SpectrumSize.m,
    this.density = SpectrumGroupDensity.regular,
    this.direction = Axis.horizontal,
    this.quiet = false,
    this.emphasized = false,
    this.justified = false,
    this.staticColor,
    this.semanticLabel,
    this.style,
  });

  /// The options, in order.
  final List<SpectrumToggleOption<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on.
  final bool multiSelectionEnabled;

  /// Whether all of them can be off.
  final bool emptySelectionAllowed;

  /// Whether options with an icon show only the icon.
  final bool iconsOnly;

  /// The size.
  final SpectrumSize size;

  /// The space between the buttons.
  final SpectrumGroupDensity density;

  /// Whether the buttons are in a row or in a column.
  final Axis direction;

  /// Whether a button that is off has a background only on hover.
  final bool quiet;

  /// Whether a button that is on has the accent colour instead of black.
  final bool emphasized;

  /// Whether the buttons share the whole width.
  final bool justified;

  /// White or black, for a button on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the buttons, over [SpectrumThemeData.toggleButtonStyle].
  ///
  /// [quiet] buttons don't use `side` and `shadows`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).toggleButtonStyle];
    final byValue = {for (final option in options) option.value: option};
    return RawSegmentedButton<T>(
      options: [for (final option in options) option.value],
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      isEnabled: (value) => byValue[value]!.enabled,
      labelOf: (value) => byValue[value]!.label,
      semanticLabel: semanticLabel,
      direction: direction,
      minimumSize: Size.zero,
      mouseCursor: SpectrumPart.cursor(
        layers,
        enabled: onSelectionChanged != null,
      ),
      layoutBuilder: (context, items) => SpectrumJoined(
        direction: direction,
        mainAxisSize: justified ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: direction == Axis.vertical
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        spacing: _gap(density, size),
        children: [
          for (final item in items)
            justified
                ? Expanded(child: item)
                : direction == Axis.horizontal
                ? Flexible(child: item)
                : item,
        ],
      ).within(direction),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        final i = options.indexOf(option);
        final spot = SpectrumToolSpot(
          size: size,
          joined: density == SpectrumGroupDensity.compact,
          direction: direction,
          isFirst: i == 0,
          isLast: i == options.length - 1,
          child: const SizedBox.shrink(),
        );
        return SpectrumPressable(
          child: spectrumToolBox(
            SpectrumPart(context, layers, states, size: size),
            icon: option.icon,
            words: iconsOnly && option.icon != null ? null : Text(option.label),
            staticColor: staticColor,
            corners: spot.cornersOf,
            on: states.contains(WidgetState.selected),
            quiet: quiet,
            emphasized: emphasized,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The buttons for one decision, such as those of a dialog. They are side by
/// side, or below each other when they don't fit.
///
/// At the end of a dialog, put the main button last.
///
/// ```dart
/// SpectrumButtonGroup(
///   alignment: MainAxisAlignment.end,
///   children: [
///     SpectrumButton(
///       variant: SpectrumButtonVariant.secondary,
///       onPressed: cancel,
///       child: const Text('Cancel'),
///     ),
///     SpectrumButton(
///       variant: SpectrumButtonVariant.accent,
///       onPressed: save,
///       child: const Text('Save'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Actions}
class SpectrumButtonGroup extends StatelessWidget {
  /// A group of [children], usually of [SpectrumButton]s.
  const SpectrumButtonGroup({
    super.key,
    required this.children,
    this.size = SpectrumSize.m,
    this.alignment = MainAxisAlignment.start,
    this.direction = Axis.horizontal,
    this.semanticLabel,
  });

  /// The buttons.
  final List<Widget> children;

  /// The size of the buttons, which decides the space between them. It doesn't
  /// change the buttons.
  final SpectrumSize size;

  /// Where the buttons are in the available space.
  final MainAxisAlignment alignment;

  /// Whether the buttons are side by side or always below each other.
  final Axis direction;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final gap = size == SpectrumSize.xs || size == SpectrumSize.s ? 8.0 : 12.0;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: direction == Axis.vertical
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: switch (alignment) {
                MainAxisAlignment.end => CrossAxisAlignment.end,
                MainAxisAlignment.center => CrossAxisAlignment.center,
                _ => CrossAxisAlignment.start,
              },
              spacing: gap,
              children: children,
            )
          : RawActionBar(
              spacing: gap,
              overflowSpacing: gap,
              alignment: alignment,
              children: children,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty<SpectrumSize>('size', size));
  }
}
