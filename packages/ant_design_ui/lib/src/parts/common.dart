import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// One part at its states: its size, its style and what its states say.
class AntPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  AntPart(
    BuildContext context,
    List<AntStyle?> layers,
    Set<WidgetState> states, {
    AntSize size = AntSize.middle,
  }) : this._(AntTheme.of(context), context, layers, states, size);

  AntPart._(
    this.theme,
    this.context,
    List<AntStyle?> layers,
    Set<WidgetState> given,
    this.size,
  ) : // A phone's parts know no pointer over them.
      states = theme.isMobile && given.contains(WidgetState.hovered)
          ? given.difference(const {WidgetState.hovered})
          : given,
      look = RawStyleOf(layers, given),
      direction = Directionality.of(context);

  /// Where it is built.
  final BuildContext context;

  /// Its states.
  final Set<WidgetState> states;

  /// Its size.
  final AntSize size;

  /// The theme round it.
  final AntThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// The colours.
  AntColors get colors => theme.colors;

  /// The type.
  AntTextTheme get type => theme.textTheme;

  /// The heights and the room.
  AntMetrics get metrics => theme.metrics;

  /// The corners.
  AntCorners get corners => theme.corners;

  /// Whether the phone's parts show.
  bool get isMobile => theme.isMobile;

  /// Under a pointer.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Under a press.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Keyboard focus on it.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Off.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Wrong.
  bool get isError => states.contains(WidgetState.error);

  /// On.
  bool get isSelected => states.contains(WidgetState.selected);

  /// How high a control of this size is.
  double get height => metrics.height(size);

  /// The corner of a control of this size.
  double get radius => corners.of(size);

  /// The corner of a round end: half the part's height, at most the theme's
  /// [AntCorners.fullMaxRadius].
  double get roundEnd => corners.fullMaxRadius ?? double.infinity;

  /// A corner with a number of its [own], less under an
  /// [AntCorners.fullMaxRadius] of 24.
  double corner(double own) =>
      own * math.min(1, (corners.fullMaxRadius ?? 24) / 24);

  /// The words of a computer's control of this size: only a large one's are
  /// larger.
  TextStyle get words => size == AntSize.large ? type.large : type.base;

  /// The size of those words, and of an icon beside them.
  double get em => words.fontSize!;

  /// [tone] at these states: under a press, under a pointer, or at rest.
  Color toneOf(AntTone tone) => isPressed
      ? tone.active
      : isHovered
      ? tone.hover
      : tone.base;

  /// One of three colours at these states.
  Color pick(Color rest, Color hover, Color active) => isPressed
      ? active
      : isHovered
      ? hover
      : rest;

  /// The words' colour where nothing else says one.
  Color get inkOwn => isDisabled ? colors.textQuaternary : colors.text;

  /// The colour of the line the style draws round the part: its side's, or its
  /// side colour.
  Color? get rimColor => look.side?.color ?? look.sideColor;

  /// How wide that line is; null where the style has no side.
  double? get rimWidth => switch (look.side) {
    null => null,
    BorderSide(style: BorderStyle.none) => 0,
    final side => side.width,
  };

  /// The line round the part in a border: the style's, or one of 1 in [own].
  BorderSide rimOr(Color own) => rimWidth == 0
      ? BorderSide.none
      : BorderSide(color: rimColor ?? own, width: rimWidth ?? 1);

  /// [own] with the side and the shadows of the style alone, where a part puts
  /// the rest of it on by itself.
  AntFace rimmed(AntFace own) => own.copyWith(
    line: look.side?.color,
    lineWidth: rimWidth,
    isRimmed: look.side == null && look.shadows == null ? null : true,
    shadows: look.shadows,
  );

  /// [own] with what the style gives, with [rim] its side and shadows too, and
  /// with [ring] the ring of focus.
  AntFace face(AntFace own, {bool ring = true, bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      focus: ring && isFocused && !isDisabled ? true : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The corners of [own] once the style has had its say.
  BorderRadius cornersOf(AntFace own) =>
      look.borderRadius?.resolve(direction) ??
      own.corners ??
      BorderRadius.circular(own.radius.isFinite ? own.radius : 999);

  /// The words' colour: the style's, or [own].
  Color ink(Color own) => look.foregroundColor ?? own;

  /// An icon's colour: the style's, or [own].
  Color iconInk(Color own) => look.iconColor ?? look.foregroundColor ?? own;

  /// The words' style: [own] with the style's over it, in [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The room inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it: a hand, and a sign over one that is off,
  /// unless a style gives another.
  static MouseCursor cursor(List<AntStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor ??
      (enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden);

  /// A piece with [own] as this part's face; without the [ring] of focus where
  /// something else shows it, and without the [rim] on a piece of a box.
  Widget surface(
    AntFace own, {
    Duration duration = antMid,
    Curve curve = Curves.ease,
    bool ring = true,
    bool rim = true,
    Widget? child,
  }) => AntSurface(
    face: face(own, ring: ring, rim: rim),
    duration: duration,
    curve: curve,
    child: child,
  );
}

/// The side of a page round a menu: its ground, and whether its words are white.
/// Not exported.
class AntSideScope extends InheritedWidget {
  /// The side round [child].
  const AntSideScope({
    super.key,
    required this.ground,
    required this.dark,
    required super.child,
  });

  /// Its ground.
  final Color ground;

  /// Whether the words on it are white.
  final bool dark;

  /// The side round [context], if there is one.
  static AntSideScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntSideScope>();

  @override
  bool updateShouldNotify(AntSideScope old) =>
      old.ground != ground || old.dark != dark;
}

/// What a finger lays over a phone's part while it holds it.
const Color antVeil = Color(0x14000000);

/// How high a line is on a phone where nothing says so: as high as the typeface
/// itself.
const double antOwnLine = 7 / 6;

/// How much of a phone's part is left once it is off.
const double antOffShare = 0.4;

/// [child], pale while it [off] on a phone; a computer's parts have a colour
/// for that.
Widget antPale(AntPart part, Widget child) => part.isMobile && part.isDisabled
    ? Opacity(opacity: antOffShare, child: child)
    : child;

/// Words that pass from one colour to the next as their piece does.
class AntWords extends StatefulWidget {
  /// [child] in [style].
  const AntWords({
    super.key,
    required this.style,
    this.icon,
    this.iconSize,
    this.maxLines,
    this.textAlign,
    this.duration = antMid,
    this.curve = Curves.ease,
    required this.child,
  });

  /// The words' style; its colour is the icons' too.
  final TextStyle style;

  /// The icons' colour, where it is another.
  final Color? icon;

  /// The icons' size; the words' when null.
  final double? iconSize;

  /// The most lines they take.
  final int? maxLines;

  /// How they stand.
  final TextAlign? textAlign;

  /// How long a change takes.
  final Duration duration;

  /// How it goes.
  final Curve curve;

  /// The words.
  final Widget child;

  @override
  State<AntWords> createState() => _AntWordsState();
}

class _AntWordsState extends State<AntWords> {
  AntColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final theme = AntTheme.of(context);
    final turned = _colors != null && _colors != theme.colors;
    _colors = theme.colors;
    final maxLines = widget.maxLines;
    return AnimatedDefaultTextStyle(
      duration:
          turned ||
              theme.isMobile ||
              RawMotionScope.of(context) == RawMotionMode.off
          ? Duration.zero
          : widget.duration,
      curve: widget.curve,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(
            color: widget.icon ?? DefaultTextStyle.of(context).style.color,
            size: widget.iconSize ?? widget.style.fontSize,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A pressable part: its target at least what a finger or a pointer needs.
class AntPressable extends StatelessWidget {
  /// A target round [child].
  const AntPressable({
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
  Widget build(BuildContext context) =>
      RawTapTargetPadding(minSize: minSize, alignment: alignment, child: child);
}

/// [layers] of a part as the one style of a part inside it, without the face
/// and the corner: the nearest value wins.
AntStyle antInnerStyle(List<AntStyle?> layers) =>
    antItemStyle(RawStyle.layered(layers))!;

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
AntStyle? antItemStyle(AntStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// [style], a theme's, without its side and its shadows: for a button that has
/// no box to put them round.
AntStyle? antBoxlessStyle(AntStyle? style) => style?.copyWith(
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// Tells [builder] whether a part that has the focus shows it: after a key, and
/// not after a finger or a mouse brought it. Not exported.
class AntFocusShown extends StatefulWidget {
  /// Watches a part that has the focus while [focused].
  const AntFocusShown({
    super.key,
    required this.focused,
    required this.builder,
  });

  /// Whether the part has the focus.
  final bool focused;

  /// Draws it.
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<AntFocusShown> createState() => _AntFocusShownState();
}

class _AntFocusShownState extends State<AntFocusShown> {
  late final RawFocusShown _ring;
  // The part is about to be built with what it hears.
  bool _building = true;

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (!_building && mounted) setState(() {});
    });
    if (widget.focused) _ring.onFocusChange(true);
    _building = false;
  }

  @override
  void didUpdateWidget(AntFocusShown old) {
    super.didUpdateWidget(old);
    if (old.focused == widget.focused) return;
    _building = true;
    _ring.onFocusChange(widget.focused);
    _building = false;
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ring.value);
}

/// Lets a small sign take presses round it, as far as there is room beside it,
/// and takes no more of the layout for that. Not exported.
class AntReach extends SingleChildRenderObjectWidget {
  /// A wider reach for [child].
  const AntReach({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(RawTapTargets.of(context).sizeOn());

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach).least = RawTapTargets.of(context).sizeOn();
}

class _RenderReach extends RenderProxyBox {
  _RenderReach(this.least);

  Size least;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final middle = size.center(Offset.zero);
    final reach = Rect.fromCenter(
      center: middle,
      width: math.max(size.width, least.width),
      height: math.max(size.height, least.height),
    );
    if (!reach.contains(position)) return false;
    // The nearest place in it, or its middle where that is only its edge.
    final nearest = Offset(
      position.dx.clamp(0, math.max(0, size.width - 0.1)),
      position.dy.clamp(0, math.max(0, size.height - 0.1)),
    );
    return antHit(result, child!, nearest) || antHit(result, child!, middle);
  }
}

/// Tests [box] at [place], wherever the pointer is. Not exported.
bool antHit(BoxHitTestResult result, RenderBox box, Offset place) =>
    result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(place),
      position: place,
      hitTest: (result, _) => box.hitTest(result, position: place),
    );

/// The line round a piece that floats over a dark phone's page, whose colour is
/// the page's own there. Not exported.
Color? antEdge(AntPart part) =>
    part.isMobile && part.colors.isDark ? part.colors.border : null;

/// A line of the width of a device's thinnest that still shows.
class AntHairline extends StatelessWidget {
  /// A line in [color].
  const AntHairline({super.key, this.color, this.direction = Axis.horizontal});

  /// Its colour; the line in a card when null.
  final Color? color;

  /// Along the page or down it.
  final Axis direction;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: direction == Axis.vertical ? 1 : null,
    height: direction == Axis.horizontal ? 1 : null,
    child: ColoredBox(
      color: color ?? AntTheme.of(context).colors.borderSecondary,
    ),
  );
}
