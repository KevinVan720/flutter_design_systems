import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/one_choice.dart';
import '../../parts/own_pointer.dart';
import '../../parts/press_timing.dart';
import '../../theme.dart';

/// What a [FrostedPressable] is for a screen reader.
enum FrostedPressRole {
  /// A button.
  button,

  /// A link.
  link,

  /// A tab, which is [FrostedPressable.selected] or not.
  tab,

  /// A control that is [FrostedPressable.checked] or not, as a radio button.
  control,
}

// How far a pressed face sinks: a little, eased, never a spring.
const double _pressedScale = 0.97;

/// Makes its [child] a control that can be pressed, as all controls of Frosted:
/// with the keyboard focus, Enter and Space, the mouse pointer for a link, a
/// tap target large enough for a finger, and what a screen reader reads.
///
/// While pressed it is a little smaller, or with [ringInside] only lighter.
/// Under the pointer and with the focus the glass becomes clearer
/// ([FrostedFocusRing]).
///
/// Use it for a card or a row of your own. With null as [onPressed] it is
/// disabled.
///
/// ```dart
/// FrostedPressable(
///   onPressed: open,
///   semanticLabel: 'Everyday account',
///   radius: 18,
///   child: card,
/// )
/// ```
class FrostedPressable extends StatelessWidget {
  /// Makes [child] a control.
  const FrostedPressable({
    required this.onPressed,
    this.child,
    this.builder,
    this.onLongPress,
    this.semanticLabel,
    this.value,
    this.role = FrostedPressRole.button,
    this.selected,
    this.toggled,
    this.checked,
    this.expanded,
    this.inMutuallyExclusiveGroup = false,
    this.radius = 0,
    this.shape,
    this.ringInsets = EdgeInsets.zero,
    this.ringInside = false,
    this.excludeChild = true,
    this.pressedOpacity = 1,
    this.padded = true,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(
         child != null || builder != null,
         'A FrostedPressable needs a child or a builder.',
       );

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called by a long press.
  final VoidCallback? onLongPress;

  /// What can be pressed.
  final Widget? child;

  /// Builds what can be pressed from the states of the control, with [child].
  final Widget Function(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  )?
  builder;

  /// Its name for a screen reader; null reads the child.
  final String? semanticLabel;

  /// Its value for a screen reader, after the name.
  final String? value;

  /// What it is for a screen reader.
  final FrostedPressRole role;

  /// Whether it is selected, as a tab; null for a control that can't be. When
  /// it is, it doesn't change under the pointer.
  final bool? selected;

  /// Whether it is on, as a switch; null for a control without that.
  final bool? toggled;

  /// Whether it is checked, as a radio button; null for a control without that.
  final bool? checked;

  /// Whether what it opens is open; null for a control without that.
  final bool? expanded;

  /// Whether only one control of its group can be checked, as with radio
  /// buttons.
  final bool inMutuallyExclusiveGroup;

  /// The corner radius of its focus ring.
  final double radius;

  /// The shape of its focus ring, instead of [radius].
  final OutlinedBorder? shape;

  /// The distance of the focus ring from the edges of the child. A negative one
  /// is outside, as for the background of a selected row.
  final EdgeInsetsGeometry ringInsets;

  /// Whether the focus is shown inside the edges, as for the row of a list.
  final bool ringInside;

  /// Whether [semanticLabel] replaces what a screen reader reads of the child.
  final bool excludeChild;

  /// The opacity while it is pressed.
  final double pressedOpacity;

  /// Whether the tap target needs space round the control. False is for a link
  /// in a line of text.
  final bool padded;

  /// The focus node; null uses its own.
  final FocusNode? focusNode;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    // A control stands at the platform's touch target round its face (the
    // floor, 40), live or not, as Material pads
    // its targets: its node, its reach and its layout are that square, and
    // going inert never moves what stands round it.
    // A choice of a one-choice set is a radio, as RawSegmentedButton's.
    return selected != null && FrostedOneChoice.of(context)
        ? _FrostedChoice(this)
        : _pressable(focusNode, oneChoice: false);
  }

  // What a screen reader hears it as: a link, a tab, a switch, one of a
  // group, a checkbox, else a button.
  RawButtonRole _buttonRole(bool oneChoice) {
    if (role == FrostedPressRole.link) return RawButtonRole.link;
    if (role == FrostedPressRole.tab) return RawButtonRole.tab;
    if (toggled != null) return RawButtonRole.toggleSwitch;
    if (inMutuallyExclusiveGroup || oneChoice) return RawButtonRole.radio;
    if (checked != null) return RawButtonRole.checkbox;
    return role == FrostedPressRole.button
        ? RawButtonRole.button
        : RawButtonRole.none;
  }

  Widget _pressable(FocusNode? node, {required bool oneChoice}) => RawButton(
    onPressed: onPressed,
    onLongPress: onLongPress,
    focusNode: node,
    autofocus: autofocus,
    selected: selected ?? toggled ?? checked ?? false,
    semanticLabel: semanticLabel,
    semanticValue: value,
    role: _buttonRole(oneChoice),
    semanticSelected: oneChoice ? null : selected,
    checked: toggled ?? (oneChoice ? selected : checked),
    expanded: expanded,
    excludeSemantics: excludeChild && semanticLabel != null,
    builder: (context, states, child) => frostedPressableSurface(
      context,
      // The chosen one of a set keeps its face under a pointer: shaded, it
      // reads as switched off right after the press that chose it. A row has
      // no face, and answers.
      (selected ?? false) &&
              !ringInside &&
              (FrostedOwnPointer.maybeOf(context) ?? true)
          ? (states.toSet()..remove(WidgetState.hovered))
          : states,
      builder?.call(context, states, child) ?? child!,
      radius: radius,
      shape: shape,
      ringInsets: ringInsets,
      ringInside: ringInside,
      pressedOpacity: pressedOpacity,
      padded: padded,
    ),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onLongPress', onLongPress))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        EnumProperty<FrostedPressRole>(
          'role',
          role,
          defaultValue: FrostedPressRole.button,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        FlagProperty(
          'inMutuallyExclusiveGroup',
          value: inMutuallyExclusiveGroup,
          ifTrue: 'inMutuallyExclusiveGroup',
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: 0))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'ringInsets',
          ringInsets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('ringInside', value: ringInside, ifTrue: 'ringInside'))
      ..add(
        FlagProperty(
          'excludeChild',
          value: excludeChild,
          ifFalse: 'excludeChild: false',
        ),
      )
      ..add(DoubleProperty('pressedOpacity', pressedOpacity, defaultValue: 1))
      ..add(FlagProperty('padded', value: padded, ifFalse: 'padded: false'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// One choice of a one-choice set: the arrows go from it to the next, which is
// chosen then, as in any group of radios.
class _FrostedChoice extends StatefulWidget {
  const _FrostedChoice(this.choice);

  final FrostedPressable choice;

  @override
  State<_FrostedChoice> createState() => _FrostedChoiceState();
}

class _FrostedChoiceState extends State<_FrostedChoice> {
  FocusNode? _own;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choice = widget.choice;
    final node =
        choice.focusNode ??
        (_own ??= FocusNode(debugLabel: 'FrostedPressable'));
    return RawRovingFocusItem(
      focusNode: node,
      enabled: choice.onPressed != null,
      selected: choice.selected!,
      onMovedTo: choice.selected! ? null : choice.onPressed,
      child: choice._pressable(node, oneChoice: true),
    );
  }
}

/// Tells its child whether the pointer is over it. For Frosted's radio buttons,
/// whose [RawRadio] knows it only in Flutter's traditional highlight mode.
class FrostedPointerHover extends StatefulWidget {
  /// Builds the child of [builder].
  const FrostedPointerHover({required this.builder, super.key});

  /// Builds the child, with whether the pointer is over it.
  final Widget Function(BuildContext context, bool hovered) builder;

  @override
  State<FrostedPointerHover> createState() => _FrostedPointerHoverState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Widget Function(BuildContext, bool)>.has(
        'builder',
        builder,
      ),
    );
  }
}

class _FrostedPointerHoverState extends State<FrostedPointerHover> {
  bool _hovered = false;

  void _hover(bool hovered) {
    if (hovered != _hovered) setState(() => _hovered = hovered);
  }

  // Opaque, so the region counts as hit and the radio's own detector above it
  // takes the press.
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => _hover(true),
    onExit: (_) => _hover(false),
    child: widget.builder(context, _hovered),
  );
}

/// Draws [child] as a [FrostedPressable] does in [states], with its tap target
/// round it. For a control that gets its press and its focus from elsewhere, as
/// a radio button.
Widget frostedPressableSurface(
  BuildContext context,
  Set<WidgetState> states,
  Widget child, {
  double radius = 0,
  OutlinedBorder? shape,
  EdgeInsetsGeometry ringInsets = EdgeInsets.zero,
  bool ringInside = false,
  double pressedOpacity = 1,
  bool padded = true,
}) {
  // All three always stand round the face, so a press or a focus coming
  // and going eases (from where it is, when it turns mid-way) and the
  // face's own state is kept. A press sinks the glass a little, its
  // words at full strength: a face fading to 0.7 read as a disabled
  // one and took its words under 4.5:1. The press lands almost at once and
  // the release eases out (frostedPressTiming).
  final pressed = states.contains(WidgetState.pressed);
  // A row, lit from inside its edge (a list's, a menu's, an accordion's
  // heading), doesn't sink: its words stay on their keyline and its plate
  // shows under the finger, as a list row's highlight does.
  final sinks = !ringInside;
  final motion = FrostedMotion.of(context);
  final timing = frostedPressTiming(motion, pressed: pressed);
  child = AnimatedScale(
    scale: pressed && sinks ? _pressedScale : 1,
    duration: timing,
    curve: motion.curve,
    child: child,
  );
  child = AnimatedOpacity(
    opacity: pressed ? pressedOpacity : 1,
    duration: timing,
    curve: motion.curve,
    child: child,
  );
  child = FrostedFocusRing(
    shown: states.contains(WidgetState.focused),
    hovered: states.contains(WidgetState.hovered),
    pressed: pressed && !sinks,
    radius: radius,
    shape: shape,
    insets: ringInsets,
    inside: ringInside,
    child: child,
  );
  // The control spans the target round its face.
  return padded ? FrostedHitSlop(child: child) : child;
}

// How far a part's rim catches the light under a pointer: half the
// keyboard's.
const double _hoverLit = .5;

/// Shows the keyboard focus and the pointer on glass: the glass of [child]
/// becomes clearer and its border lighter. With the pointer it does so less
/// than with the focus. Under Reduce Motion it changes at once.
///
/// With [inside] only what is behind the child becomes clearer, as for the row
/// of a list.
///
/// ```dart
/// FrostedFocusRing(shown: focused, radius: 12, child: child)
/// ```
class FrostedFocusRing extends StatelessWidget {
  /// Makes the glass of [child] clearer while it is [shown].
  const FrostedFocusRing({
    required this.child,
    this.shown = true,
    this.hovered = false,
    this.pressed = false,
    this.radius = 0,
    this.shape,
    this.insets = EdgeInsets.zero,
    this.inside = false,
    super.key,
  });

  /// The control.
  final Widget child;

  /// Whether it has the keyboard focus.
  final bool shown;

  /// Whether the pointer is over it.
  final bool hovered;

  /// Whether it is pressed, for a row that doesn't become smaller.
  final bool pressed;

  /// The corner radius.
  final double radius;

  /// The shape, instead of [radius].
  final OutlinedBorder? shape;

  /// The distance of the shape from the edges of [child].
  final EdgeInsetsGeometry insets;

  /// Whether only what is behind [child] becomes clearer.
  final bool inside;

  @override
  Widget build(BuildContext context) {
    // A row that draws its own clearing holds it.
    if (FrostedClearingHeld.of(context)) return child;
    // A part that answers a pointer in its own drawing takes none here.
    final hovered = this.hovered && !FrostedOwnPointer.of(context);
    final level = shown || pressed
        ? 1.0
        : hovered
        ? FrostedClearing.hover
        : 0.0;
    return FrostedCleared(
      level: level,
      pressed: pressed,
      lit: shown
          ? 1
          : hovered || pressed
          ? _hoverLit
          : 0,
      outline: _outline(radius, shape),
      insets: insets,
      inside: inside,
      child: child,
    );
  }

  // The face's outline, without its stroke.
  static OutlinedBorder _outline(double radius, OutlinedBorder? shape) =>
      shape?.copyWith(side: BorderSide.none) ??
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(math.max(0, radius)),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('shown', value: shown, ifFalse: 'shown: false'))
      ..add(FlagProperty('hovered', value: hovered, ifTrue: 'hovered'))
      ..add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'))
      ..add(DoubleProperty('radius', radius, defaultValue: 0))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'insets',
          insets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(FlagProperty('inside', value: inside, ifTrue: 'inside'));
  }
}
