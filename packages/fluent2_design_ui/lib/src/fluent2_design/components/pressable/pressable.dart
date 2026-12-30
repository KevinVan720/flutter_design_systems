import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/one_choice.dart';
import '../../theme.dart';

/// What a [Fluent2Pressable] is for a screen reader.
enum Fluent2PressRole {
  /// Something that can be pressed.
  button,

  /// Something that leads to another page.
  link,
}

/// The state that decides a control's colours. Get it from
/// [Fluent2PressStates.press].
enum Fluent2Press {
  /// Neither hovered nor pressed.
  rest,

  /// Hovered.
  hover,

  /// Pressed.
  pressed,

  /// Disabled.
  disabled;

  /// The colour for this state; without a [disabled] colour, a disabled control
  /// gets [rest].
  Color pick(Color rest, Color hover, Color pressed, [Color? disabled]) =>
      switch (this) {
        Fluent2Press.rest => rest,
        Fluent2Press.hover => hover,
        Fluent2Press.pressed => pressed,
        Fluent2Press.disabled => disabled ?? rest,
      };
}

/// Reads a control's states by name.
extension Fluent2PressStates on Set<WidgetState> {
  /// Whether the mouse is over it.
  bool get hovered => contains(WidgetState.hovered);

  /// Whether it shows the keyboard focus.
  bool get focused => contains(WidgetState.focused);

  /// Whether it is pressed.
  bool get pressed => contains(WidgetState.pressed);

  /// Whether it can be used.
  bool get enabled => !contains(WidgetState.disabled);

  /// Whether it is selected, checked or on.
  bool get selected => contains(WidgetState.selected);

  /// Whether its value is wrong.
  bool get error => contains(WidgetState.error);

  /// The state that decides the colours: disabled, then pressed, then hovered.
  Fluent2Press get press => contains(WidgetState.disabled)
      ? Fluent2Press.disabled
      : pressed
      ? Fluent2Press.pressed
      : hovered
      ? Fluent2Press.hover
      : Fluent2Press.rest;
}

/// Makes any widget a Fluent control, for a row or a tile of your own: with
/// taps, keyboard, focus ring, mouse cursor and a role for screen readers.
///
/// [builder] gets the states; [Fluent2PressStates.press] turns them into one
/// for the colours. Without [onPressed] and [onLongPress] it is disabled.
///
/// ```dart
/// Fluent2Pressable(onPressed: open, semanticLabel: 'Open file', builder: (context, states) => ColoredBox(color: states.press.pick(rest, hover, pressed), child: row))
/// ```
class Fluent2Pressable extends StatelessWidget {
  /// A control drawn by [builder], or by [child] in every state. Give one of
  /// the two.
  const Fluent2Pressable({
    super.key,
    required this.onPressed,
    this.child,
    this.builder,
    this.semanticLabel,
    this.value,
    this.hint,
    this.role = Fluent2PressRole.button,
    this.selected,
    this.toggled,
    this.checked,
    this.mixed = false,
    this.inGroup = false,
    this.expanded,
    this.isError = false,
    this.radius,
    this.shape,
    this.ringInsets = EdgeInsets.zero,
    this.ring = true,
    this.excludeChild = true,
    this.semantics = true,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.keys,
    this.mouseCursor,
    this.statesController,
    this.padded = true,
    AlignmentGeometry? childAlignment,
    this.mergeSemantics = true,
  }) : childAlignment = childAlignment ?? AlignmentDirectional.center,
       assert(
         (child == null) != (builder == null),
         'a pressable draws a child or a builder, one of the two',
       );

  /// Called when pressed; null disables it, unless there is an [onLongPress].
  final VoidCallback? onPressed;

  /// The content, the same in every state.
  final Widget? child;

  /// Builds the content for the current states.
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// The name for a screen reader; when null, the text inside.
  final String? semanticLabel;

  /// The value for a screen reader.
  final String? value;

  /// A hint for a screen reader.
  final String? hint;

  /// Whether it is a button or a link.
  final Fluent2PressRole role;

  /// Whether it is selected, for one option of several; otherwise null.
  final bool? selected;

  /// Whether it is on, for a switch or a toggle button; otherwise null.
  final bool? toggled;

  /// Whether it is checked, for a check box or a radio button; otherwise null.
  final bool? checked;

  /// Whether a check box is partly checked.
  final bool mixed;

  /// Whether it is a radio button, one of several of which one is selected.
  final bool inGroup;

  /// Whether it is open, for something that opens and closes; otherwise null.
  final bool? expanded;

  /// Whether its value is wrong, which adds [WidgetState.error].
  final bool isError;

  /// The focus ring's corner radius; [Fluent2ThemeData.radiusMedium] when null.
  final double? radius;

  /// The focus ring's outline; it wins over [radius].
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// The space between the edge and the focus ring.
  final EdgeInsetsGeometry ringInsets;

  /// Whether it draws a focus ring. Set it to false when the content draws its
  /// own.
  final bool ring;

  /// Whether [semanticLabel] replaces the text inside for a screen reader.
  final bool excludeChild;

  /// Whether it is announced to a screen reader. Set it to false when something
  /// around it already says what it is.
  final bool semantics;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// More keys that press it while it is focused, besides Enter and Space.
  final Map<LogicalKeyboardKey, VoidCallback>? keys;

  /// The mouse cursor; a hand when null, while it can be pressed.
  final MouseCursor? mouseCursor;

  /// The controller of its states.
  final WidgetStatesController? statesController;

  /// Whether it has at least the minimum tap area on a touch platform. The
  /// content keeps its size.
  final bool padded;

  /// Where the content is in a larger tap area.
  final AlignmentGeometry childAlignment;

  /// Whether a screen reader gets it as one item. Set it to false when there
  /// are controls inside that should be reachable on their own.
  final bool mergeSemantics;

  bool get _live => onPressed != null || onLongPress != null;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final action = keys?[event.logicalKey];
    if (!_live || action == null) return KeyEventResult.ignored;
    action();
    return KeyEventResult.handled;
  }

  // What a screen reader hears it as ([semantics] false: nothing): a link, a
  // switch, one of a group, a checkbox, else a button.
  RawButtonRole _buttonRole(bool oneChoice) {
    if (!semantics) return RawButtonRole.none;
    if (role == Fluent2PressRole.link) return RawButtonRole.link;
    if (toggled != null) return RawButtonRole.toggleSwitch;
    if (inGroup || oneChoice) return RawButtonRole.radio;
    if (checked != null || mixed) return RawButtonRole.checkbox;
    return role == Fluent2PressRole.button
        ? RawButtonRole.button
        : RawButtonRole.none;
  }

  @override
  Widget build(BuildContext context) {
    final on = (selected ?? false) || (checked ?? false) || (toggled ?? false);
    // One choice of a set (a segment, a tag of a one-choice group) is a radio,
    // checked or not, as ui_core's RawSegmentedButton announces a segment.
    final oneChoice = selected != null && Fluent2OneChoice.of(context);
    final buttonRole = _buttonRole(oneChoice);
    final drawn = builder;
    final face = child;
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      selected: on,
      isError: isError,
      statesController: statesController,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: mouseCursor,
      onKeyEvent: keys == null || keys!.isEmpty ? null : _key,
      semanticLabel: semantics ? semanticLabel : null,
      semanticValue: semantics ? value : null,
      semanticHint: semantics ? hint : null,
      role: buttonRole,
      semanticSelected: semantics && !oneChoice ? selected : null,
      checked: semantics ? toggled ?? (oneChoice ? selected : checked) : null,
      mixed: buttonRole == RawButtonRole.checkbox && mixed,
      expanded: semantics ? expanded : null,
      excludeSemantics: !semantics || (excludeChild && semanticLabel != null),
      mergeSemantics: mergeSemantics,
      // Fluent's controls answer a press with their own face, not a click.
      enableFeedback: false,
      builder: (context, states, _) => Fluent2PressTarget(
        states: states,
        radius: radius,
        shape: shape,
        ringInsets: ringInsets,
        ring: ring,
        padded: padded,
        childAlignment: childAlignment,
        child: drawn != null ? drawn(context, states) : face!,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)?
        >.has('builder', builder),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(
        EnumProperty<Fluent2PressRole>(
          'role',
          role,
          defaultValue: Fluent2PressRole.button,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(FlagProperty('inGroup', value: inGroup, ifTrue: 'inGroup'))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'ringInsets',
          ringInsets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('ring', value: ring, ifFalse: 'ring: false'))
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifFalse: 'mergeSemantics: false',
        ),
      )
      ..add(
        FlagProperty(
          'excludeChild',
          value: excludeChild,
          ifFalse: 'excludeChild: false',
        ),
      )
      ..add(
        FlagProperty(
          'semantics',
          value: semantics,
          ifFalse: 'semantics: false',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(
        DiagnosticsProperty<Map<LogicalKeyboardKey, VoidCallback>>(
          'keys',
          keys,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('padded', value: padded, ifFalse: 'padded: false'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'childAlignment',
          childAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      );
  }
}

/// Draws the focus ring and adds the tap area of a [Fluent2Pressable], for a
/// control with its own gestures.
class Fluent2PressTarget extends StatelessWidget {
  /// [child] with a focus ring and a tap area.
  const Fluent2PressTarget({
    super.key,
    required this.states,
    required this.child,
    this.radius,
    this.shape,
    this.ringInsets = EdgeInsets.zero,
    this.ring = true,
    this.padded = true,
    AlignmentGeometry? childAlignment,
  }) : childAlignment = childAlignment ?? AlignmentDirectional.center;

  /// The states; the ring shows while they contain [WidgetState.focused].
  final Set<WidgetState> states;

  /// The content.
  final Widget child;

  /// See [Fluent2Pressable.radius].
  final double? radius;

  /// See [Fluent2Pressable.shape].
  final WidgetStateProperty<OutlinedBorder?>? shape;

  /// See [Fluent2Pressable.ringInsets].
  final EdgeInsetsGeometry ringInsets;

  /// See [Fluent2Pressable.ring].
  final bool ring;

  /// See [Fluent2Pressable.padded].
  final bool padded;

  /// See [Fluent2Pressable.childAlignment].
  final AlignmentGeometry childAlignment;

  @override
  Widget build(BuildContext context) {
    final ringAt = ringInsets.resolve(Directionality.maybeOf(context));
    final ringed = !ring || !states.focused
        ? child
        : Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              child,
              Positioned.fromRelativeRect(
                rect: RelativeRect.fromLTRB(
                  ringAt.left,
                  ringAt.top,
                  ringAt.right,
                  ringAt.bottom,
                ),
                child: IgnorePointer(
                  child: Fluent2FocusRing(
                    radius: radius,
                    shape: shape?.resolve(states),
                  ),
                ),
              ),
            ],
          );
    if (!padded || !Fluent2Layout.padded(context)) return ringed;
    // Centred, or a joined face against its partner (a split button's
    // halves, a tag's two parts): the target grows away from the join.
    return RawTapTargetPadding(
      minSize: Fluent2Layout.minTapTargetOf(context),
      alignment: childAlignment,
      child: ringed,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStateProperty<OutlinedBorder?>>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'ringInsets',
          ringInsets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('ring', value: ring, ifFalse: 'ring: false'))
      ..add(FlagProperty('padded', value: padded, ifFalse: 'padded: false'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'childAlignment',
          childAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      );
  }
}

/// Fluent's focus ring: a dark and a light line, so it shows on any background.
/// A [Fluent2Pressable] draws it by itself.
///
/// ```dart
/// Positioned.fill(child: Fluent2FocusRing())
/// ```
class Fluent2FocusRing extends StatelessWidget {
  /// A focus ring with the corners [radius] or the outline [shape].
  const Fluent2FocusRing({super.key, this.radius, this.shape});

  /// The corner radius; [Fluent2ThemeData.radiusMedium] when null.
  final double? radius;

  /// The outline; it wins over [radius].
  final OutlinedBorder? shape;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final outer = Fluent2ChromeMetrics.focusOuter;
    final radius = this.radius ?? t.radiusMedium;
    final drawn = shape;
    if (drawn != null) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          shape: drawn.copyWith(
            side: BorderSide(color: c.strokeFocus2, width: outer),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(outer),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              // A corner less round by the line it lies in.
              shape:
                  (RawCornerBorder.maybeFrom(drawn)
                              ?.inset(EdgeInsets.all(outer)) ??
                          drawn)
                      .copyWith(
                        side: BorderSide(
                          color: c.strokeFocus1,
                          width: Fluent2ChromeMetrics.focusInner,
                        ),
                      ),
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.strokeFocus2, width: outer),
      ),
      child: Padding(
        padding: EdgeInsets.all(outer),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              (radius - outer).clamp(0, double.infinity),
            ),
            border: Border.all(
              color: c.strokeFocus1,
              width: Fluent2ChromeMetrics.focusInner,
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
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      );
  }
}
