import 'dart:math' as math;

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
class AuroraPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  AuroraPart(BuildContext context, List<AuroraStyle?> layers, this.states)
    : _layers = layers,
      theme = AuroraTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      isTouch = RawTapTargets.of(context).inputOn() == RawInput.touch {
    effects = auroraEffectsOf(context, style: look);
  }

  final List<AuroraStyle?> _layers;

  /// Its states.
  final Set<WidgetState> states;

  /// The theme round it.
  final AuroraThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// Whether a finger uses it: it is drawn larger.
  final bool isTouch;

  /// Its light.
  late final AuroraEffects effects;

  /// The greys and inks.
  AuroraColors get colors => theme.colors;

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

  /// The grey of a raised piece under a pointer. In the light look, with no
  /// light to say it, it stands out from the page's own grey.
  Color get raisedOver => isPlain && !colors.isDark
      ? Color.lerp(colors.raisedOver, colors.chosen, 0.4)!
      : colors.raisedOver;

  /// The height of a control: 38 for a pointer, 44 for a finger.
  double get height => isTouch ? 44 : 38;

  /// [own] with the side and the shadows of the style alone, where a part puts
  /// the rest of it on by itself. A face that only shows in use is there at rest
  /// with them, clear.
  AuroraFace rimmed(AuroraFace own) {
    final color = look.sideColor, shadows = look.shadows;
    final side = look.side ?? (color == null ? null : BorderSide(color: color));
    final shows =
        side != null && side.style != BorderStyle.none ||
        shadows != null && shadows.isNotEmpty;
    final face = own.copyWith(rim: side, shadows: shadows);
    if (own.opacity > 0 || !shows) return face;
    return face.copyWith(
      fill: own.fill.withValues(alpha: 0),
      hairline: 0,
      opacity: isDisabled ? 0.5 : 1,
    );
  }

  /// Whether the style has a line of its own for what is wrong.
  bool get hasErrorSide {
    if (!isError) return false;
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.error}),
    );
    return rest.side != look.side || rest.sideColor != look.sideColor;
  }

  /// [own] with what the style gives, with [rim] its side and shadows too, and
  /// what the states ask of every part: half there when it is off, and the line
  /// of focus.
  AuroraFace face(AuroraFace own, {bool rim = true}) {
    final radius = look.borderRadius?.resolve(direction).topLeft.x;
    final given = isDisabled ? own.unlit() : own;
    final face = given.copyWith(
      fill: look.backgroundColor,
      radius: radius,
      opacity: isDisabled ? 0.5 * own.opacity : null,
      line: isFocused && !isDisabled ? 1 : null,
    );
    return rim ? rimmed(face) : face;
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
  static MouseCursor? cursor(List<AuroraStyle?> layers, {bool enabled = true}) {
    final given = RawStyleOf(layers, {
      if (!enabled) WidgetState.disabled,
    }).mouseCursor;
    return given;
  }

  /// A piece with [own] as this part's face; without the [rim] of the style on
  /// what is no box of its own.
  Widget surface(
    AuroraFace own, {
    bool rim = true,
    bool busy = false,
    bool running = false,
    Widget? child,
  }) => AuroraSurface(
    face: face(own, rim: rim),
    states: states,
    effects: effects,
    busy: busy,
    running: running,
    child: child,
  );
}

/// Words and icons in one colour.
Widget auroraWords(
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
class AuroraWords extends StatefulWidget {
  /// [child] in [style].
  const AuroraWords({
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
  State<AuroraWords> createState() => _AuroraWordsState();
}

class _AuroraWordsState extends State<AuroraWords> {
  AuroraColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = AuroraTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    return AnimatedDefaultTextStyle(
      duration: turned || RawMotionScope.of(context) == RawMotionMode.off
          ? Duration.zero
          : const Duration(milliseconds: 150),
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(color: DefaultTextStyle.of(context).style.color),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A pressable part: the pointer's place for its light, its target at least
/// what a finger or a pointer needs, and [builder]'s face.
class AuroraPressable extends StatelessWidget {
  /// Builds the face with [builder].
  const AuroraPressable({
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
    child: AuroraTouch(child: child),
  );
}

/// The tallest a piece's round ends are: a taller piece keeps this corner.
const double auroraRound = 22;

/// The least height a dialog's or a sheet's content scrolls in by itself: a
/// field with its name, at the reader's text size.
double auroraFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// The buttons at the foot of a dialog or a sheet, in a row, or under each
/// other with the main one on top where a row has no room; null when there are
/// none.
Widget? auroraFoot(List<Widget> actions, {double gap = 24}) => actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: gap),
        child: RawActionBar(children: actions),
      );

/// [layers] of a part as the one style of a part inside it, without the face
/// and the corner: the nearest value wins, and of the light value by value.
AuroraStyle auroraInnerStyle(List<AuroraStyle?> layers) {
  final whole = auroraItemStyle(RawStyle.layered(layers))!;
  return whole.copyWith(
    slots: {
      ...whole.slots,
      AuroraEffects.slot: WidgetStateProperty.resolveWith((states) {
        AuroraEffects? light;
        for (final layer in layers.reversed) {
          final given = layer?.slots[AuroraEffects.slot]?.resolve(states);
          if (given is AuroraEffects) light = light?.merge(given) ?? given;
        }
        return light;
      }),
    },
  );
}

/// [style] without its side and its shadows, for a part that has no box: a
/// theme's, on a button of words alone.
AuroraStyle? auroraBoxlessStyle(AuroraStyle? style) => style?.copyWith(
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
AuroraStyle? auroraItemStyle(AuroraStyle? style) =>
    auroraBoxlessStyle(style)?.copyWith(
      backgroundColor: const WidgetStatePropertyAll(null),
      borderRadius: const WidgetStatePropertyAll(null),
      padding: const WidgetStatePropertyAll(null),
      minimumSize: const WidgetStatePropertyAll(null),
    );

/// The initials' style on a picture of someone [size] across. Not exported.
TextStyle auroraAvatarLetters(AuroraPart part, double size) => part.text(
  part.theme.textTheme.caption.copyWith(
    fontSize: size / 3,
    height: 1.2,
    fontVariations: const [FontVariation.weight(600)],
  ),
  part.ink(part.colors.ink),
);

/// How high a field of one line is: a control's height, and more where the reader's
/// letters are larger. Not exported.
double auroraFieldHeight(BuildContext context, AuroraPart part) {
  final words = part.theme.textTheme.body;
  return math.max(
    part.height + (part.isTouch ? 2 : 4),
    MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height! +
        22,
  );
}
