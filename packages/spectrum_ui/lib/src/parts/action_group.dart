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

/// How close the tools of a group stand.
///
/// {@category Actions}
enum SpectrumGroupDensity {
  /// Each tool a box of its own.
  regular,

  /// As one box, with a thin gap between its parts.
  compact,
}

/// What a group tells the tools in it, and where one stands in it. Not
/// exported.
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

  /// How large the tools are.
  final SpectrumSize size;

  /// Their colour on a picture.
  final SpectrumStaticColor? staticColor;

  /// Whether they show their boxes only while they are used.
  final bool quiet;

  /// Whether what is on is in the accent.
  final bool emphasized;

  /// Whether they can be used.
  final bool enabled;

  /// Whether they stand as one box.
  final bool joined;

  /// The way the group runs.
  final Axis direction;

  /// Whether this tool is the first.
  final bool isFirst;

  /// Whether this tool is the last.
  final bool isLast;

  /// The spot [context] is in, or null outside a group.
  static SpectrumToolSpot? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumToolSpot>();

  /// The tool's corners: [radius] where the group ends, none inside it.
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

/// Tools that belong together: cut, copy and paste. The arrow keys go through
/// them, and Tab leaves the group.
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

  /// The tools; one that names no size or colour takes the group's.
  final List<Widget> children;

  /// How large they are.
  final SpectrumSize size;

  /// How close they stand.
  final SpectrumGroupDensity density;

  /// Along the page, or down it.
  final Axis direction;

  /// Whether they show their boxes only while they are used.
  final bool quiet;

  /// Whether they share the whole width.
  final bool justified;

  /// Whether they can be used.
  final bool enabled;

  /// Their colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// The group's name for a screen reader.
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

/// One choice of a [SpectrumToggleButtonGroup].
///
/// {@category Actions}
@immutable
class SpectrumToggleOption<T> {
  /// The choice [value], which reads [label] and shows [icon] before it.
  const SpectrumToggleOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its words; a screen reader's where only the icon shows.
  final String label;

  /// An icon before the words, or in their place.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// Tools that are on or off and belong together: bold, italic and underline.
/// The arrow keys go through them.
///
/// For one choice of several that is always made take a
/// `SpectrumSegmentedControl`.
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
  /// A group of [options] with [selected] on.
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

  /// The choices.
  final List<SpectrumToggleOption<T>> options;

  /// What is on.
  final Set<T> selected;

  /// Called with what is on after a press; null turns the group off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be on.
  final bool multiSelectionEnabled;

  /// Whether none can be on.
  final bool emptySelectionAllowed;

  /// Whether an option with an icon shows that alone.
  final bool iconsOnly;

  /// How large they are.
  final SpectrumSize size;

  /// How close they stand.
  final SpectrumGroupDensity density;

  /// Along the page, or down it.
  final Axis direction;

  /// Whether one that is off shows its box only while it is used.
  final bool quiet;

  /// Whether what is on is in the accent.
  final bool emphasized;

  /// Whether they share the whole width.
  final bool justified;

  /// Their colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.toggleButtonStyle]: the faces, words and
  /// icons of the options, the corner and the padding.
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

/// Buttons that answer one question, side by side; where the row has no room
/// for all, they stand under each other.
///
/// The main one comes last where the group stands at the end of a dialog.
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
  /// A group of [children], mostly [SpectrumButton]s.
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

  /// How large they are, which decides how far apart they stand.
  final SpectrumSize size;

  /// Where they stand in the room there is.
  final MainAxisAlignment alignment;

  /// Along the page, or always under each other.
  final Axis direction;

  /// The group's name for a screen reader.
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
