import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/ring.dart';
import '../face/surface.dart';
import '../face/touch.dart';
import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// One part at its states: its style, its feel and what its states say.
class HyperPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  HyperPart(BuildContext context, List<HyperStyle?> layers, this.states)
    : _layers = layers,
      theme = HyperTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      ground = HyperGround.of(context),
      isStrong = MediaQuery.maybeHighContrastOf(context) ?? false {
    feel = hyperFeelOf(context, style: look);
  }

  final List<HyperStyle?> _layers;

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

  /// Its feel.
  late final HyperFeel feel;

  /// The look's colours.
  HyperColors get colors => theme.colors;

  /// Its accent: the feel's, or the theme's.
  Color get accent => feel.accent ?? colors.accent;

  /// The line round what opens over a page: in the dark, where no shadow shows
  /// and a card under it can have its colour, and in a theme without shadows.
  Color? get floatEdge => colors.isDark && !colors.isScene && !isStrong
      ? const Color(0x1FFFFFFF)
      : flatEdge;

  /// The line round a bar or a round button over a page, in a theme without
  /// shadows.
  Color? get flatEdge => feel.lift != 0
      ? null
      : colors.isDark
      ? const Color(0x1FFFFFFF)
      : colors.rule;

  /// The line of the keyboard, and the frame of a field with the caret: the
  /// accent, strong enough for every ground.
  Color get ring => hyperRing(colors, accent);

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

  /// [own] with the line and the shadows of the style alone, where a part puts
  /// the rest of it on by itself.
  HyperFace rimmed(HyperFace own) {
    final color = look.sideColor;
    return own.copyWith(
      rim:
          look.side ??
          (color == null
              ? null
              : BorderSide(
                  color: color,
                  width: own.edgeWidth > 0 ? own.edgeWidth : 1,
                )),
      shadows: look.shadows,
    );
  }

  /// [face], a field's, with the line of the style. Where the style has one line
  /// for every state, focus and what is wrong keep their colour on it: [says].
  /// Where it takes the line away the field has none, focused and wrong too: it
  /// stands in a box of the app's, which has the one line.
  HyperFace rimmedField(HyperFace face, {required Color? says}) {
    final own = rimmed(face);
    final rim = own.rim;
    if (rim == null || says == null || rim.style == BorderStyle.none) {
      return own;
    }
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.focused, WidgetState.error}),
    );
    if (rest.side != look.side || rest.sideColor != look.sideColor) return own;
    return own.copyWith(
      rim: BorderSide(color: says, width: rim.width),
    );
  }

  /// [own] with what the style and the feel give, with [rim] the style's line
  /// and shadows too, and the outline of keyboard focus.
  HyperFace face(HyperFace own, {bool rim = true}) {
    final given = look.borderRadius?.resolve(direction).topLeft.x;
    final face = own.copyWith(
      fill: look.backgroundColor,
      radius: given ?? own.radius * feel.corners!,
      smooth: own.smooth * feel.smooth!,
      line: isFocused ? 1 : null,
      edge: isStrong && own.edge == null && own.opacity == 1
          ? colors.rule
          : null,
      edgeWidth: isStrong && own.edge == null ? 1 : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The words' colour: the style's, or [own].
  Color ink(Color own) =>
      isDisabled ? colors.inkOff : look.foregroundColor ?? own;

  /// An icon's colour: the style's, or [own].
  Color iconInk(Color own) => isDisabled
      ? colors.inkOff
      : look.iconColor ?? look.foregroundColor ?? own;

  /// The words' style: [own] with the style's over it, in [ink].
  TextStyle text(TextStyle own, Color ink) {
    final given = look.textStyle;
    // A colour in the style's words counts where it sets none for the part.
    final color = isDisabled || look.foregroundColor != null
        ? ink
        : given?.color ?? ink;
    return own.merge(given).copyWith(color: color);
  }

  /// The room inside: the style's, or [own] at the theme's density.
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it.
  static MouseCursor? cursor(List<HyperStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A piece with [own] as this part's face; without the [rim] of the style on
  /// what is no box of its own.
  Widget surface(
    HyperFace own, {
    bool rim = true,
    double? sink,
    bool tilts = false,
    bool washes = true,
    Color? wash,
    double hoverBy = 1,
    EdgeInsets overhang = EdgeInsets.zero,
    Widget? child,
    Color? foreground,
    Widget Function(BuildContext context, Color foreground)? builder,
  }) => HyperSurface(
    face: face(own, rim: rim),
    states: states,
    feel: feel,
    sink: sink,
    tilts: tilts,
    washes: washes,
    wash: wash,
    hoverBy: hoverBy,
    overhang: overhang,
    foreground: foreground,
    builder: builder,
    child: child,
  );
}

/// Choices side by side in a bar that is lower than a finger needs: the bar is
/// drawn as high as it is, and the room above and below it is theirs too. Not
/// exported.
class HyperReach extends SingleChildRenderObjectWidget {
  /// [child] with that room.
  const HyperReach({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(RawTapTargets.of(context).sizeOn().height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach).least = RawTapTargets.of(context)
          .sizeOn()
          .height;
}

class _RenderReach extends RenderShiftedBox {
  _RenderReach(this._least) : super(null);

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  Size _with(Size child, BoxConstraints constraints) =>
      constraints.constrain(Size(child.width, math.max(child.height, _least)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _least);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _least);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _with(child!.getDryLayout(constraints), constraints);

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    size = _with(child.size, constraints);
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      ((size.height - child.size.height) / 2).floorToDouble(),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child!;
    final at = (child.parentData! as BoxParentData).offset;
    final y = (position.dy - at.dy).clamp(0.0, child.size.height - 0.01);
    return result.addWithPaintOffset(
      offset: Offset(at.dx, position.dy - y),
      position: position,
      hitTest: (result, at) => child.hitTest(result, position: at),
    );
  }
}

/// [own] as firm as a row's first line: the words in an empty field.
TextStyle hyperFirm(TextStyle own, HyperPart part) {
  final firm = part.theme.textTheme.bodyStrong;
  return own.copyWith(
    fontWeight: firm.fontWeight,
    fontVariations: firm.fontVariations,
  );
}

/// The row of an app's places at a phone's foot: the round button that stands
/// in it is glass too. Not exported.
class HyperDockScope extends InheritedWidget {
  /// Tells [child].
  const HyperDockScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperDockScope>() != null;

  @override
  bool updateShouldNotify(HyperDockScope old) => false;
}

/// Whether what floats at a phone's foot can be seen through as [part] says. Not
/// exported.
bool hyperFootIsGlass(HyperPart part) =>
    part.colors.bar.a * part.feel.glass!.tint! < 0.995;

/// The glass of what floats at a phone's foot: the bar and the round button
/// beside it. The page goes under it all the time, so it covers more than other
/// glass, in a clearer colour. An app's own [HyperColors.bar] stays, and so does
/// a solid one. Not exported.
Color hyperFootFill(HyperPart part) {
  final c = part.colors;
  if (!hyperFootIsGlass(part)) return c.bar;
  final page = c.page;
  if (c.isScene) {
    return c.bar == page.withValues(alpha: 0.42)
        ? _clearer(page).withValues(alpha: 0.78)
        : c.bar;
  }
  final own = c.isDark ? HyperColors.dark : HyperColors.light;
  if (c.bar == own.onPicture.bar) return c.bar.withValues(alpha: 0.74);
  return !c.isDark && c.bar == page.withValues(alpha: 0.58)
      ? Color.lerp(page, const Color(0xFFFFFFFF), 0.45)!.withValues(alpha: 0.56)
      : c.bar;
}

// [shade] stronger, and brighter as long as white words read well on it.
Color _clearer(Color shade) {
  final own = HSLColor.fromColor(shade);
  var clear = own.withSaturation(math.min(own.saturation * 1.25, 1));
  for (var i = 0; i < 10; i++) {
    final next = clear.withLightness(math.min(clear.lightness + 0.01, 1));
    if (1.05 / (next.toColor().computeLuminance() + 0.05) < 6) break;
    clear = next;
  }
  return clear.toColor();
}

/// One run of Tab's stops, in the app's own way of going to them: the bar at a
/// page's top is one, and what goes by under it another. Sorted by their
/// places alone, the rows that have gone up behind the bar would come before
/// it, and its buttons between two rows. Not exported.
class HyperTabRun extends StatelessWidget {
  /// Round a box or a sliver.
  const HyperTabRun({super.key, required this.child});

  /// What Tab goes through as one.
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: ReadingOrderTraversalPolicy(
      requestFocusCallback: FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback,
    ),
    child: child,
  );
}

/// A bar of tools: a menu that opens in one stands beside it, and the line of
/// keyboard focus on a tool stays inside it. Not exported.
class HyperToolbarScope extends InheritedWidget {
  /// Tells [child].
  const HyperToolbarScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperToolbarScope>() != null;

  /// [face], a tool's: as round as the bar, with the line on its own edge.
  static HyperFace faceOf(BuildContext context, HyperFace face) =>
      of(context) ? face.copyWith(radius: 100, smooth: 0, lineGap: -2.5) : face;

  @override
  bool updateShouldNotify(HyperToolbarScope old) => false;
}

/// A field that folds away under a page's title: its words go before it does.
/// Not exported.
class HyperFolding extends InheritedWidget {
  /// Tells [child].
  const HyperFolding({super.key, required this.words, required super.child});

  /// How much of the words shows.
  final Animation<double> words;

  /// That of the field at [context]; null for a field that stays.
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperFolding>()?.words;

  @override
  bool updateShouldNotify(HyperFolding old) => words != old.words;
}

/// The pill under what is chosen in a bar at the top, or [atFoot]: a bar is as
/// grey as the page, and there it is a little fainter than on a white card.
Color hyperChosenInBar(HyperColors c, {bool atFoot = false}) => c.isScene
    ? c.chosen
    : c.chosen.withValues(
        alpha:
            c.chosen.a *
            (!c.isDark
                ? 0.75
                : atFoot
                ? 0.83
                : 1),
      );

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
    this.fades = true,
    required this.child,
  });

  /// Whether a new colour fades in; not where [HyperSurface.builder] says when
  /// it comes.
  final bool fades;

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
      duration: turned || !widget.fades ? Duration.zero : time.duration,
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

/// How large a round picture [size] wide is at the reader's text size: never
/// smaller, and at most twice as large.
double hyperGrown(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);

/// The buttons at the foot of a dialog or a sheet: two of one width side by
/// side, or each on a line of its own where their words have no room. Null
/// when there are none.
Widget? hyperFoot(List<Widget> actions, {double gap = 23}) => actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: gap),
        // Over each other the last, the main one, stands on top.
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
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// [style], a theme's, without its line and its shadows: for what has no box to
/// put them round, such as a button of words alone. Not exported.
HyperStyle? hyperBoxlessStyle(HyperStyle? style) => style?.copyWith(
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// How high a line of [words] is at the reader's text size.
double hyperLineHeight(BuildContext context, TextStyle words) {
  final painter = TextPainter(
    text: TextSpan(text: '0', style: words),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

/// How high a field of one line is: 54, and more where the reader's letters are
/// larger.
double hyperFieldHeight(BuildContext context, HyperPart part) => math.max(
  part.height(54),
  hyperLineHeight(context, part.theme.textTheme.body) + 30,
);
