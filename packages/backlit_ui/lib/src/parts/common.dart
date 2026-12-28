import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// One part at its states: its style, its light and what its states say.
class BacklitPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  BacklitPart(BuildContext context, List<BacklitStyle?> layers, this.states)
    : theme = BacklitTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      isTouch = RawTapTargets.of(context).inputOn() == RawInput.touch {
    final own = backlitEffectsOf(context, style: look);
    // A part that is off has its lamps off.
    effects = isDisabled ? own.copyWith(light: 0) : own;
  }

  /// Its states.
  final Set<WidgetState> states;

  /// The theme round it.
  final BacklitThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// Whether a finger uses it: it is drawn larger.
  final bool isTouch;

  /// How much of its light shows.
  late final BacklitEffects effects;

  /// The walls, panels, openings and inks.
  BacklitColors get colors => theme.colors;

  /// Whether it has no light: its states show in their form without it.
  bool get isPlain => effects.light == 0;

  /// Its [states] without the mouse. Names one picks between (tabs, segments,
  /// the places of a bar or a rail) keep their face under it: only their ink
  /// takes it.
  Set<WidgetState> get still => states.difference(const {WidgetState.hovered});

  /// Under a pointer.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Under a press.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Under a pointer or a press.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Keyboard focus on it.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Off.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Wrong.
  bool get isError => states.contains(WidgetState.error);

  /// Whether its fill says that a pointer is on it, because no light does.
  bool get fillSaysOver => isPlain || effects.hover == 0;

  /// The fill of a raised panel in its states.
  Color get raised => _stepped(colors.raised, colors.raisedOver);

  /// The fill of the main action in its states.
  Color get eclipse => _stepped(colors.eclipse, colors.eclipseOver);

  /// [rest] with nothing on it, [over] under a pointer and a step further
  /// under a press.
  Color _stepped(Color rest, Color over) {
    if (!isOver || !fillSaysOver) return rest;
    return isPressed ? Color.lerp(over, colors.ink, 0.12)! : over;
  }

  /// The height of a control: 42 for a pointer, 46 for a finger.
  double get height => isTouch ? 46 : 42;

  /// [own] with what the style gives and what the states ask of every part:
  /// half there and without light when it is off, and the line of focus.
  BacklitFace face(BacklitFace own) {
    final radius = look.borderRadius?.resolve(direction).topLeft.x;
    final face = isDisabled ? own.unlit() : own;
    return face.copyWith(
      fill: look.backgroundColor,
      radius: radius,
      opacity: isDisabled ? 0.5 * own.opacity : null,
      line: isFocused && !isDisabled ? 1 : null,
    );
  }

  /// What is wrong or destroys something, with and without light.
  Color get danger => colors.danger;

  /// The words' colour: the style's, or [own].
  Color ink(Color own) =>
      isDisabled ? colors.inkOff : look.foregroundColor ?? own;

  /// An icon's colour: the style's, or [own].
  Color iconInk(Color own) => isDisabled
      ? colors.inkOff
      : look.iconColor ?? look.foregroundColor ?? own;

  /// The words' style: [own] with the style's over it, in [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The room inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it.
  static MouseCursor? cursor(
    List<BacklitStyle?> layers, {
    bool enabled = true,
  }) {
    final given = RawStyleOf(layers, {
      if (!enabled) WidgetState.disabled,
    }).mouseCursor;
    return given;
  }

  /// A piece with [own] as this part's face; one that floats is [over] a
  /// colour.
  Widget surface(
    BacklitFace own, {
    bool busy = false,
    bool isWall = false,
    Color? over,
    Widget? child,
  }) => BacklitSurface(
    face: face(own),
    states: states,
    effects: effects,
    busy: busy,
    isWall: isWall,
    over: over,
    child: child,
  );
}

/// Words and icons in one colour.
Widget backlitWords(
  Widget child, {
  required TextStyle style,
  Color? icon,
  double? iconSize,
  int? maxLines,
  TextAlign? textAlign,
}) => IconTheme.merge(
  data: IconThemeData(color: icon ?? style.color, size: iconSize),
  child: DefaultTextStyle(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    child: child,
  ),
);

/// Words that change colour as light does: quickly, never at once.
class BacklitWords extends StatelessWidget {
  /// [child] in [style].
  const BacklitWords({
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
    required this.child,
  });

  /// The words' style; its colour is the icons' too.
  final TextStyle style;

  /// The most lines they take.
  final int? maxLines;

  /// How they stand.
  final TextAlign? textAlign;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedDefaultTextStyle(
    duration: RawMotionScope.of(context) == RawMotionMode.off
        ? Duration.zero
        : const Duration(milliseconds: 150),
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    child: Builder(
      builder: (context) => IconTheme.merge(
        data: IconThemeData(color: DefaultTextStyle.of(context).style.color),
        child: child,
      ),
    ),
  );
}

/// A pressable part: the pointer's place for its light, its target at least
/// what a finger or a pointer needs, and [builder]'s face.
class BacklitPressable extends StatelessWidget {
  /// Builds the face with [builder].
  const BacklitPressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    required this.child,
  });

  /// The least target; the app's when null.
  final Size? minSize;

  /// Where the face stands in a larger target.
  final AlignmentGeometry alignment;

  /// The face.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTapTargetPadding(
    minSize: minSize,
    alignment: alignment,
    child: BacklitTouch(child: child),
  );
}

/// Says to what stands on it that the panel below is a raised one, so that an
/// avatar there takes the other fill and stays a round of its own.
class BacklitOnRaised extends InheritedWidget {
  /// Below [child] is a raised panel.
  const BacklitOnRaised({super.key, required super.child});

  /// Whether [context] stands on a raised panel.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BacklitOnRaised>() != null;

  @override
  bool updateShouldNotify(BacklitOnRaised oldWidget) => false;
}

/// The tallest a piece's round ends are: a taller piece keeps this corner.
const double backlitRound = 23;

/// The least height a dialog's or a sheet's content scrolls in by itself: a
/// field with its name, at the reader's text size.
double backlitFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(46) + 40;

/// The buttons at the foot of a dialog or a sheet; null when there are none.
Widget? backlitFoot(List<Widget> actions, {double gap = 26}) => actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: gap),
        child: backlitActions(actions),
      );

/// [children] in a row at its end while they fit, else in one column, the main
/// one on top; with room between two for the light.
Widget backlitActions(List<Widget> children) =>
    RawActionBar(spacing: 14, overflowSpacing: 14, children: children);

/// [layers] of a part as the one style of a part inside it, without the face
/// and the corner: the nearest value wins, and of the light value by value.
BacklitStyle backlitInnerStyle(List<BacklitStyle?> layers) {
  final whole = backlitItemStyle(RawStyle.layered(layers))!;
  return whole.copyWith(
    slots: {
      ...whole.slots,
      BacklitEffects.slot: WidgetStateProperty.resolveWith((states) {
        BacklitEffects? light;
        for (final layer in layers.reversed) {
          final given = layer?.slots[BacklitEffects.slot]?.resolve(states);
          if (given is BacklitEffects) light = light?.merge(given) ?? given;
        }
        return light;
      }),
    },
  );
}

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
BacklitStyle? backlitItemStyle(BacklitStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
);

/// The room between the title of a dialog or a sheet and what is under it. Not
/// exported.
const double backlitTitleGap = 17;

/// How much larger a picture of someone is drawn for the text size in effect,
/// up to half again. Not exported.
double backlitAvatarScale(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 1.5);
