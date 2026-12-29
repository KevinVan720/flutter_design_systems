import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'row_face.dart';
import 'row_place.dart';

/// A row of a list: something before it, a line or two of words and something
/// after them.
///
/// It is 56 high with one line, and grey from edge to edge while it is held. In
/// a [WeListGroup] it stands on the group's ground, by itself on none. The one
/// that is [selected] of many stays a pale grey. A row that opens a page ends in
/// an [showChevron].
///
/// [WeListTile.toggle] is a row that switches something. A row that opens
/// a page and has a switch as well has a thin line between the two: the words
/// open the page, the switch only switches.
///
/// ```dart
/// WeListTile(
///   title: const Text('Proof the studio map'),
///   subtitle: const Text('Open studio'),
///   trailing: const Text('2h'),
///   showChevron: true,
///   onTap: openTask,
/// )
/// ```
///
/// {@category Containers}
class WeListTile extends StatelessWidget {
  /// A row that says [title].
  const WeListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.showChevron = false,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : value = null,
       onChanged = null;

  /// A row with a switch at [value]. A press anywhere on it switches; with
  /// [onTap] a press on the words calls that instead, and only the switch
  /// switches.
  ///
  /// ```dart
  /// WeListTile.toggle(
  ///   title: const Text('Reminders'),
  ///   value: reminders,
  ///   onChanged: (next) => setState(() => reminders = next),
  /// )
  /// ```
  const WeListTile.toggle({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required bool this.value,
    required this.onChanged,
    this.onTap,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : trailing = null,
       onLongPress = null,
       showChevron = false,
       selected = false,
       enabled = true;

  /// Its first line.
  final Widget title;

  /// Its second line.
  final Widget? subtitle;

  /// What stands before the words.
  final Widget? leading;

  /// What stands after them.
  final Widget? trailing;

  /// Called on a press; null for a row that is not pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether its switch is on; null for a row without one of its own.
  final bool? value;

  /// Called with the value its switch asks for; null turns the switch off.
  final ValueChanged<bool>? onChanged;

  /// Whether an arrow at its end says that it leads on.
  final bool showChevron;

  /// Whether it is the one chosen.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// What a screen reader says in place of its words.
  final String? semanticLabel;

  /// Its focus when it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states when it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [WeThemeData.listTileStyle]: the ground, the words, the icons, the corner, the padding, the least size and the cursor.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).listTileStyle];
    if (value case final on?) {
      if (onTap == null) return _switches(context, layers, on);
      return _split(
        context,
        layers,
        WeSwitch(value: on, onChanged: onChanged, semanticLabel: _name),
      );
    }
    if (trailing case final WeSwitch end when onTap != null) {
      return _split(context, layers, end);
    }
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          context,
          WePart(context, layers, {
            if (selected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? onTap ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      // A control at the row's end, such as its menu, is reached apart from it.
      mergeSemantics: trailing == null,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: enabled),
      builder: (context, states, _) {
        final row = _row(context, WePart(context, layers, states));
        // A row is as tall as a finger needs; what makes a target larger would
        // make one node of the row and its control.
        return trailing == null ? WePressable(child: row) : row;
      },
    );
  }

  // What a screen reader calls the switch.
  String? get _name =>
      semanticLabel ??
      switch (title) {
        Text(:final data?) => data,
        _ => null,
      };

  // The whole row is the switch.
  Widget _switches(BuildContext context, List<WeStyle?> layers, bool on) {
    final change = onChanged;
    final switchStyle = WeTheme.of(context).switchStyle;
    return RawButton(
      role: RawButtonRole.toggleSwitch,
      onPressed: change == null ? null : () => change(!on),
      checked: on,
      selected: on,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: change != null),
      builder: (context, states, _) => WePressable(
        child: _row(
          context,
          WePart(
            context,
            layers,
            states.difference(const {WidgetState.selected}),
          ),
          end: weSwitchFace(
            context,
            WePart(context, [
              switchStyle,
            ], states.difference(const {WidgetState.focused})),
            value: on,
          ),
        ),
      ),
    );
  }

  // The words are one button, [control] another, a line between them.
  Widget _split(BuildContext context, List<WeStyle?> layers, Widget control) {
    final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
    final corners =
        WeRowPlace.maybeOf(context)?.resolve(part.direction) ??
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.control);
    final ltr = part.direction == TextDirection.ltr;
    // What a finger's target takes on either side of the switch.
    final spare = math.max(
      0.0,
      (RawTapTargets.of(context).sizeOn().width - 52) / 2,
    );
    return WeSurface(
      face: WeFace(
        fill: selected ? weRowChosen(part.colors) : const Color(0x00000000),
        corners: corners,
      ),
      child: Row(
        children: [
          Expanded(
            child: RawButton(
              onPressed: enabled ? onTap : null,
              onLongPress: enabled ? onLongPress : null,
              selected: selected,
              semanticSelected: selected ? true : null,
              semanticLabel: semanticLabel,
              focusNode: focusNode,
              statesController: statesController,
              mouseCursor: WePart.cursor(layers, enabled: enabled),
              builder: (context, states, _) => WePressable(
                child: _row(
                  context,
                  WePart(context, layers, states),
                  splits: true,
                  corners: ltr
                      ? corners.copyWith(
                          topRight: Radius.zero,
                          bottomRight: Radius.zero,
                        )
                      : corners.copyWith(
                          topLeft: Radius.zero,
                          bottomLeft: Radius.zero,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 24,
            child: WeHairline(direction: Axis.vertical),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: math.max(0, weSide - spare),
              end: math.max(0, weSide - spare),
            ),
            child: control,
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    WePart part, {
    Widget? end,
    BorderRadius? corners,
    bool splits = false,
  }) => weRow(
    context,
    part,
    lead: leading,
    title: title,
    subtitle: subtitle,
    end: splits ? null : end ?? trailing,
    arrow: showChevron && !splits,
    selected: selected && !splits,
    corners: corners,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(FlagProperty('showChevron', value: showChevron, ifTrue: 'chevron'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
