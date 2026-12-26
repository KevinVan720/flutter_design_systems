import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../face/touch.dart';
import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// One part at its states: its style, its levers and what its states say.
class HyperPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  HyperPart(BuildContext context, List<HyperStyle?> layers, this.states)
    : theme = HyperTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      ground = HyperGround.of(context),
      isStrong = MediaQuery.maybeHighContrastOf(context) ?? false {
    feel = hyperFeelOf(context, style: look);
  }

  /// Its states.
  final Set<WidgetState> states;

  /// The theme round it.
  final HyperThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// What it stands on.
  final HyperGroundKind ground;

  /// Whether the system asks for more contrast.
  final bool isStrong;

  /// Its levers.
  late final HyperFeel feel;

  /// The look's colours.
  HyperColors get colors => theme.colors;

  /// Its accent: the lever's, or the theme's.
  Color get accent => feel.accent ?? colors.accent;

  /// Words and icons on [accent].
  Color get onAccent =>
      feel.onAccent ??
      (feel.accent == null ? colors.onAccent : hyperOn(feel.accent!));

  /// Under a pointer.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Under a press.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Under a pointer or a press.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Keyboard focus on it.
  bool get isFocused => states.contains(WidgetState.focused) && !isDisabled;

  /// Chosen, or on.
  bool get isSelected => states.contains(WidgetState.selected);

  /// Off.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Wrong.
  bool get isError => states.contains(WidgetState.error);

  /// [own] at the theme's density.
  double height(double own) => theme.density.height(own, least: 20);

  /// [own] with what the style and the levers give, and the outline of
  /// keyboard focus.
  HyperFace face(HyperFace own) {
    final given = look.borderRadius?.resolve(direction).topLeft.x;
    return own.copyWith(
      fill: look.backgroundColor,
      radius: given ?? own.radius * feel.corners!,
      smooth: own.smooth * feel.smooth!,
      line: isFocused ? 1 : null,
      edge: isStrong && own.edge == null && own.opacity == 1
          ? colors.rule
          : null,
      edgeWidth: isStrong && own.edge == null ? 1 : null,
    );
  }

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

  /// The room inside: the style's, or [own] at the theme's density.
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it.
  static MouseCursor? cursor(List<HyperStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A piece with [own] as this part's face.
  Widget surface(
    HyperFace own, {
    double? sink,
    bool tilts = false,
    bool washes = true,
    Color? wash,
    Widget? child,
  }) => HyperSurface(
    face: face(own),
    states: states,
    feel: feel,
    sink: sink,
    tilts: tilts,
    washes: washes,
    wash: wash,
    child: child,
  );
}

/// White or black, whichever shows better on [color].
Color hyperOn(Color color) => color.computeLuminance() > 0.42
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

/// Words and icons in one colour.
Widget hyperWords(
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

/// Words that change colour with their part, never at once.
class HyperWords extends StatefulWidget {
  /// [child] in [style].
  const HyperWords({
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
    this.iconSize,
    required this.child,
  });

  /// The words' style; its colour is the icons' too.
  final TextStyle style;

  /// The most lines they take.
  final int? maxLines;

  /// How they stand.
  final TextAlign? textAlign;

  /// How large the icons among them are.
  final double? iconSize;

  /// The words.
  final Widget child;

  @override
  State<HyperWords> createState() => _HyperWordsState();
}

class _HyperWordsState extends State<HyperWords> {
  HyperColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From light to dark the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = HyperTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    final time = hyperTimed(
      HyperMotion.colour,
      RawMotionScope.of(context),
      effects: true,
    );
    return AnimatedDefaultTextStyle(
      duration: turned ? Duration.zero : time.duration,
      curve: time.curve,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(
            color: DefaultTextStyle.of(context).style.color,
            size: widget.iconSize,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A number on a spring: [builder] draws it on its way to [value], from
/// wherever it is. Not exported.
class HyperSprung extends StatefulWidget {
  /// [value], moved by [motion].
  const HyperSprung({
    super.key,
    required this.value,
    required this.motion,
    this.effects = false,
    required this.builder,
    this.child,
  });

  /// Where it goes.
  final double value;

  /// How it goes there.
  final RawMotion motion;

  /// Whether it is a colour or an opacity, which Reduce Motion lets change,
  /// and not a place or a size, which it doesn't.
  final bool effects;

  /// Draws it.
  final ValueWidgetBuilder<double> builder;

  /// What doesn't change with it.
  final Widget? child;

  @override
  State<HyperSprung> createState() => _HyperSprungState();
}

class _HyperSprungState extends State<HyperSprung>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(HyperSprung old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      final mode = RawMotionScope.of(context);
      widget.motion.drive(
        _at,
        widget.value,
        mode: widget.effects || mode == RawMotionMode.full
            ? mode
            : RawMotionMode.off,
        effects: widget.effects,
      );
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _at,
    builder: (context, child) => widget.builder(context, _at.value, child),
    child: widget.child,
  );
}

/// A pressable part: the pointer's place for a card that tilts, its target at
/// least what a finger or a pointer needs, and [child]'s face.
class HyperPressable extends StatelessWidget {
  /// A target round [child].
  const HyperPressable({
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
    child: HyperTouch(child: child),
  );
}

/// The least height a dialog's or a sheet's content scrolls in by itself: a
/// field with its name, at the reader's text size.
double hyperFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// The buttons at the foot of a dialog or a sheet: two of one width side by
/// side, or each on a line of its own where their words have no room. Null
/// when there are none.
Widget? hyperFoot(List<Widget> actions, {double gap = 23}) => actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: gap),
        child: RawActionBar(
          spacing: 12,
          overflowSpacing: 12,
          expanded: true,
          children: actions,
        ),
      );

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
HyperStyle? hyperItemStyle(HyperStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
);
