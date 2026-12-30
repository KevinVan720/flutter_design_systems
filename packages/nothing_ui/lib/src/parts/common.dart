import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// Where the ring of focus stands on a piece whose neighbours lie close to it,
/// or that ends at the edge of a tray: inside it.
const double nothingInside = -4;

/// Whether the pieces under it stand close together: in a tray, a row of
/// pages, a bar of tools. Not exported.
class NothingTight extends InheritedWidget {
  /// The pieces in [child] stand close together.
  const NothingTight({super.key, required super.child});

  /// Whether those at [context] do.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingTight>() != null;

  @override
  bool updateShouldNotify(NothingTight old) => false;
}

/// The ring of focus inside [child], a piece without a face of its own, in the
/// colour of its words. Not exported.
class NothingInnerRing extends StatelessWidget {
  /// A ring in [child] while [shows].
  const NothingInnerRing({
    super.key,
    required this.shows,
    required this.color,
    required this.radius,
    required this.child,
  });

  /// Whether it is there.
  final bool shows;

  /// Its colour.
  final Color color;

  /// How round the piece is.
  final double radius;

  /// The piece.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: shows
        ? _InnerRingPainter(color: color, radius: radius)
        : null,
    child: child,
  );
}

class _InnerRingPainter extends CustomPainter {
  const _InnerRingPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(radius, size.shortestSide / 2)),
    ).inflate(nothingInside + 1),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color,
  );

  @override
  bool shouldRepaint(_InnerRingPainter old) =>
      old.color != color || old.radius != radius;
}

/// How the look moves: fast first, then a long way to rest.
const Curve nothingEase = Cubic(0.2, 0.9, 0.25, 1);

/// One part at its states: its style and what its states say.
class NothingPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  NothingPart(
    BuildContext context,
    List<NothingStyle?> layers,
    this.states, {
    this.isTurning = false,
  }) : _layers = layers,
       theme = NothingTheme.of(context),
       look = RawStyleOf(layers, states),
       isTight = NothingTight.of(context),
       direction = Directionality.of(context);

  final List<NothingStyle?> _layers;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether its ground is on its way from one colour to another: see
  /// [NothingTurn].
  final bool isTurning;

  /// The theme round it.
  final NothingThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// Whether its neighbours leave no room for a ring round it.
  final bool isTight;

  /// The reading direction.
  final TextDirection direction;

  /// The colours.
  NothingColors get colors => theme.colors;

  /// The type.
  NothingTextTheme get type => theme.textTheme;

  /// The corners.
  NothingCorners get corners => theme.corners;

  /// Whether it is drawn at a desktop's sizes.
  bool get isCompact => type.density == NothingDensity.compact;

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

  /// The height of a button, a round button's width.
  double get height => isCompact ? 36 : 40;

  /// The height of a button across a dialog or a page.
  double get wideHeight => isCompact ? 42 : 48;

  /// The height of a chip and of segments.
  double get chipHeight => isCompact ? 32 : 36;

  /// The height of segments beside each other: the style's own, else a chip's.
  double get bankHeight => look.minimumSize?.height ?? chipHeight;

  /// The height of a field.
  double get fieldHeight => isCompact ? 44 : 56;

  /// The height of a row with one line.
  double get rowHeight => isCompact ? 44 : 52;

  /// The height of a row with two lines.
  double get tallRowHeight => isCompact ? 62 : 73;

  /// The height of a menu's row.
  double get menuRowHeight => isCompact ? 42 : 56;

  /// How large an icon in a row is.
  double get iconSize => isCompact ? 22 : 24;

  /// [color] as its states change it: a little toward the ink under a
  /// pointer, more under a press.
  Color over(Color color) => isDisabled
      ? color
      : isPressed
      ? colors.pressed(color)
      : isHovered
      ? colors.hovered(color)
      : color;

  /// A piece that shows only under a pointer or a press. On a card it is darker
  /// than the page, or the row would seem to go away.
  Color get veil => isDisabled || !(isHovered || isPressed)
      ? colors.ink.withValues(alpha: 0)
      : colors.ink.withValues(alpha: isPressed ? 0.14 : 0.08);

  /// The ground of the one row of an open list that a press or Return would
  /// take: a pale grey under the pointer and where the arrow keys are, darker
  /// under a press.
  Color get rowMark => isFocused && !isOver && !isDisabled
      ? colors.ink.withValues(alpha: 0.08)
      : veil;

  /// The edge of a piece that opens over the page. In the dark, where a shadow
  /// is hardly seen, a line says where it ends.
  Color? get openEdge => colors.isDark ? colors.rim : null;

  /// [color] under a pointer or a press, for a face as dark as the ink.
  Color overSolid(Color color) =>
      isOver ? Color.lerp(color, colors.page, isPressed ? 0.2 : 0.14)! : color;

  /// [own] with the side and the shadows of the style alone, where a part puts
  /// the rest of it on by itself.
  NothingFace rimmed(NothingFace own) =>
      own.copyWith(rim: look.side, shadows: look.shadows);

  /// [face], a field's, with the line of the style. Where the style has one line
  /// for every state, focus and what is wrong keep their colour on it: [says],
  /// [width] wide where the style takes the line away.
  NothingFace rimmedField(
    NothingFace face, {
    required Color? says,
    required double width,
  }) {
    final own = rimmed(face);
    final rim = own.rim;
    if (rim == null || says == null) return own;
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.focused, WidgetState.error}),
    );
    if (rest.side != look.side || rest.sideColor != look.sideColor) return own;
    return own.copyWith(
      rim: BorderSide(
        color: says,
        width: rim.style == BorderStyle.none ? width : rim.width,
      ),
    );
  }

  /// [own] with what the style gives, with [rim] its side and shadows too, and
  /// what the states ask of every part: faint when it is off, and the ring of
  /// focus.
  NothingFace face(NothingFace own, {bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      opacity: isDisabled ? 0.38 * own.opacity : null,
      focus: isFocused && !isDisabled ? 1 : null,
      focusGap: isTight && own.focusGap >= 0 ? nothingInside : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The colour of words that stand back. While the ground turns they don't:
  /// they would be lost on it.
  Color get quietInk => isTurning ? colors.ink : colors.inkMuted;

  /// What is wrong or destroys something.
  Color get danger => colors.danger;

  /// The same for words and signs.
  Color get dangerText => colors.dangerText;

  /// The words' colour: the style's, or [own]. On a [solid] face the words of
  /// a part that is off keep their colour, and the face alone goes faint.
  Color ink(Color own, {bool solid = false}) {
    final given = look.foregroundColor ?? own;
    return isDisabled && !solid
        ? given.withValues(alpha: given.a * 0.38)
        : given;
  }

  /// An icon's colour: the style's, or [own].
  Color iconInk(Color own, {bool solid = false}) {
    final given = look.iconColor ?? look.foregroundColor ?? own;
    return isDisabled && !solid
        ? given.withValues(alpha: given.a * 0.38)
        : given;
  }

  /// The words' style: [own] with the style's over it, in [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The room inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it.
  static MouseCursor? cursor(
    List<NothingStyle?> layers, {
    bool enabled = true,
  }) {
    final given = RawStyleOf(layers, {
      if (!enabled) WidgetState.disabled,
    }).mouseCursor;
    return given;
  }

  /// A piece with [own] as this part's face. Under a press it shrinks to
  /// [shrink] of its size. Without the [rim] of the style on what is no box of
  /// its own.
  Widget surface(
    NothingFace own, {
    double shrink = 1,
    bool rim = true,
    Widget? child,
  }) {
    final piece = NothingSurface(
      face: face(own, rim: rim),
      child: child,
    );
    return shrink == 1
        ? piece
        : NothingShrink(
            pressed: isPressed && !isDisabled,
            to: shrink,
            child: piece,
          );
  }
}

/// [child], smaller while it is [pressed]: a button at nine tenths.
class NothingShrink extends StatelessWidget {
  /// [child] at [to] of its size while [pressed].
  const NothingShrink({
    super.key,
    required this.pressed,
    this.to = 0.9,
    required this.child,
  });

  /// Whether a finger or a pointer holds it.
  final bool pressed;

  /// How large it is then.
  final double to;

  /// What shrinks.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: pressed && !rawReduceMotionOf(context) ? to : 1,
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : Duration(milliseconds: pressed ? 120 : 160),
    curve: nothingEase,
    child: child,
  );
}

/// Words and icons in one colour.
Widget nothingWords(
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

/// What stands on a piece that is filled while it is chosen. The piece takes a
/// moment to turn, and what stands on it turns when the ground is as far from
/// one ink as from the other, so that it can be read all the way.
class NothingTurn extends StatefulWidget {
  /// What stands on [part], which is chosen when [on].
  const NothingTurn({
    super.key,
    required this.part,
    required this.on,
    required this.builder,
  });

  /// The part, at its states now.
  final NothingPart part;

  /// Whether it is chosen.
  final bool on;

  /// Builds it with the part, and whether it is chosen, as the ground is.
  final Widget Function(BuildContext context, NothingPart part, bool on)
  builder;

  @override
  State<NothingTurn> createState() => _NothingTurnState();
}

class _NothingTurnState extends State<NothingTurn>
    with SingleTickerProviderStateMixin {
  // Made when it first turns: most pieces never do.
  AnimationController? _clock;
  late bool _on = widget.on;
  NothingColors? _colors;

  // Whether the ink of now reads better than the one before on the ground as it
  // is by now.
  bool get _turned {
    final c = widget.part.colors;
    final bare = c.main.withValues(alpha: 0);
    final (a, b, onA, onB) = widget.on
        ? (c.ink, c.onMain, bare, c.main)
        : (c.onMain, c.ink, c.main, bare);
    return b ==
        RawPalette.lerpForeground(
          a,
          b,
          _clock!.value,
          onA: onA,
          onB: onB,
          page: c.card,
        );
  }

  void _tick() {
    if (_on != widget.on && _turned || _clock!.isCompleted) {
      setState(() => _on = widget.on);
    }
  }

  @override
  void didUpdateWidget(NothingTurn old) {
    super.didUpdateWidget(old);
    final colors = widget.part.colors;
    if (_colors != null && _colors != colors ||
        RawMotionScope.of(context) == RawMotionMode.off) {
      // The ground turns at once too.
      _clock?.stop();
      _on = widget.on;
    } else if (widget.on != old.on) {
      (_clock ??= AnimationController(
        vsync: this,
        // As long as a [NothingSurface] takes.
        duration: const Duration(milliseconds: 150),
      )..addListener(_tick)).forward(from: 0);
    }
    _colors = colors;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _colors = widget.part.colors;
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.part;
    if (!(_clock?.isAnimating ?? false)) {
      return widget.builder(context, part, _on);
    }
    const chosen = {WidgetState.selected};
    // A part's style may tell the chosen from the others too.
    final told = part.states.contains(WidgetState.selected) == widget.on;
    return widget.builder(
      context,
      NothingPart(
        context,
        part._layers,
        !told
            ? part.states
            : _on
            ? part.states.union(chosen)
            : part.states.difference(chosen),
        isTurning: true,
      ),
      _on,
    );
  }
}

/// Words that change colour quickly, never at once.
class NothingWords extends StatefulWidget {
  /// [child] in [style].
  const NothingWords({
    super.key,
    required this.style,
    this.turnsAtOnce = false,
    this.maxLines,
    this.textAlign,
    required this.child,
  });

  /// The words' style; its colour is the icons' too.
  final TextStyle style;

  /// Whether they change at once after all: on a ground that turns, words that
  /// fade with it are as grey as it is half way.
  final bool turnsAtOnce;

  /// The most lines they take.
  final int? maxLines;

  /// How they stand.
  final TextAlign? textAlign;

  /// The words.
  final Widget child;

  @override
  State<NothingWords> createState() => _NothingWordsState();
}

class _NothingWordsState extends State<NothingWords> {
  NothingColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = NothingTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    return AnimatedDefaultTextStyle(
      duration:
          turned ||
              widget.turnsAtOnce ||
              RawMotionScope.of(context) == RawMotionMode.off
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

/// A pressable part: its target at least what a finger or a pointer needs.
class NothingPressable extends StatelessWidget {
  /// A target round [child].
  const NothingPressable({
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

/// The least height a dialog's or a sheet's content scrolls in by itself: a
/// field with its name, at the reader's text size.
double nothingFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// [layers] of a part as the one style of a part inside it, without the face
/// and the corner: the nearest value wins.
NothingStyle nothingInnerStyle(List<NothingStyle?> layers) =>
    nothingItemStyle(RawStyle.layered(layers))!;

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
NothingStyle? nothingItemStyle(NothingStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// [style], a theme's, without its line and its shadows: for what has no box to
/// put them round, such as a button of words alone. Not exported.
NothingStyle? nothingBoxlessStyle(NothingStyle? style) => style?.copyWith(
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);
