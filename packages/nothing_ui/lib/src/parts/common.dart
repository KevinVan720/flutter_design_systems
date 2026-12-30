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

/// The distance of the focus ring from a component that has others close to it:
/// the ring is inside it.
const double nothingInside = -4;

/// Tells components that others are close to them, as in a toolbar.
class NothingTight extends InheritedWidget {
  /// Marks the components in [child].
  const NothingTight({super.key, required super.child});

  /// Whether the components at [context] have others close to them.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingTight>() != null;

  @override
  bool updateShouldNotify(NothingTight old) => false;
}

/// The focus ring inside [child], which has no surface of its own.
class NothingInnerRing extends StatelessWidget {
  /// A ring in [child] while [shows].
  const NothingInnerRing({
    super.key,
    required this.shows,
    required this.color,
    required this.radius,
    required this.child,
  });

  /// Whether the ring is shown.
  final bool shows;

  /// Its colour.
  final Color color;

  /// The radius of its corners.
  final double radius;

  /// The component.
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

/// The curve of most changes in Nothing OS: fast at first, then slow.
const Curve nothingEase = Cubic(0.2, 0.9, 0.25, 1);

/// The style and the states of a component, for drawing it.
class NothingPart {
  /// A component with the styles [layers], of which the first one comes first,
  /// in [states].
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

  /// Whether its background is changing from one colour to another, as in
  /// [NothingTurn].
  final bool isTurning;

  /// The theme.
  final NothingThemeData theme;

  /// Its style in the [states].
  final RawStyleOf look;

  /// Whether others are so close to it that a ring around it has no space.
  final bool isTight;

  /// The direction of the text.
  final TextDirection direction;

  /// The colours of the theme.
  NothingColors get colors => theme.colors;

  /// The text styles of the theme.
  NothingTextTheme get type => theme.textTheme;

  /// The corners of the theme.
  NothingCorners get corners => theme.corners;

  /// Whether it has the sizes for a desktop.
  bool get isCompact => type.density == NothingDensity.compact;

  /// Whether the mouse is over it.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Whether it is pressed.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Whether it is hovered or pressed, and not disabled.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Whether it has the keyboard focus.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Whether it is disabled.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Whether it has an error.
  bool get isError => states.contains(WidgetState.error);

  /// The height of a button, and the width of a round one.
  double get height => isCompact ? 36 : 40;

  /// The height of a button that is as wide as its space.
  double get wideHeight => isCompact ? 42 : 48;

  /// The height of a chip and of segments.
  double get chipHeight => isCompact ? 32 : 36;

  /// The height of segments: that of the style, or that of a chip.
  double get bankHeight => look.minimumSize?.height ?? chipHeight;

  /// The height of a field.
  double get fieldHeight => isCompact ? 44 : 56;

  /// The height of a row with one line.
  double get rowHeight => isCompact ? 44 : 52;

  /// The height of a row with two lines.
  double get tallRowHeight => isCompact ? 62 : 73;

  /// The height of a row in a menu.
  double get menuRowHeight => isCompact ? 42 : 56;

  /// The size of an icon in a row.
  double get iconSize => isCompact ? 22 : 24;

  /// [color] in these states: a little darker when it is hovered, and more when
  /// it is pressed; lighter in dark mode.
  Color over(Color color) => isDisabled
      ? color
      : isPressed
      ? colors.pressed(color)
      : isHovered
      ? colors.hovered(color)
      : color;

  /// The background of something that has one only while it is hovered or
  /// pressed.
  Color get veil => isDisabled || !(isHovered || isPressed)
      ? colors.ink.withValues(alpha: 0)
      : colors.ink.withValues(alpha: isPressed ? 0.14 : 0.08);

  /// The background of the row in an open list that a press or Enter would
  /// choose.
  Color get rowMark => isFocused && !isOver && !isDisabled
      ? colors.ink.withValues(alpha: 0.08)
      : veil;

  /// The outline of something that opens above the page, in dark mode; null in
  /// light mode.
  Color? get openEdge => colors.isDark ? colors.rim : null;

  /// [color] when it is hovered or pressed, for a dark background.
  Color overSolid(Color color) =>
      isOver ? Color.lerp(color, colors.page, isPressed ? 0.2 : 0.14)! : color;

  /// [own] with only the border and the shadows of the style.
  NothingFace rimmed(NothingFace own) =>
      own.copyWith(rim: look.side, shadows: look.shadows);

  /// The surface [face] of a field with the border of the style, in the colour
  /// [says] while it has the focus or an error, unless the style has a border
  /// for that. Without a border in the style it is [width] wide then.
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

  /// A copy of [own] with the style and the states; [rim] adds the style's
  /// border and shadows.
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

  /// The colour of less important text, which is that of normal text while the
  /// background changes.
  Color get quietInk => isTurning ? colors.ink : colors.inkMuted;

  /// The colour of an error and of what deletes something.
  Color get danger => colors.danger;

  /// [danger] for text and icons.
  Color get dangerText => colors.dangerText;

  /// The colour of the text: that of the style, or [own]. On a [solid]
  /// background it doesn't get weaker when it is disabled.
  Color ink(Color own, {bool solid = false}) {
    final given = look.foregroundColor ?? own;
    return isDisabled && !solid
        ? given.withValues(alpha: given.a * 0.38)
        : given;
  }

  /// The colour of an icon: that of the style, or [own].
  Color iconInk(Color own, {bool solid = false}) {
    final given = look.iconColor ?? look.foregroundColor ?? own;
    return isDisabled && !solid
        ? given.withValues(alpha: given.a * 0.38)
        : given;
  }

  /// The text style: [own] with the style's over it, in the colour [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The space inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The mouse cursor of the style.
  static MouseCursor? cursor(
    List<NothingStyle?> layers, {
    bool enabled = true,
  }) {
    final given = RawStyleOf(layers, {
      if (!enabled) WidgetState.disabled,
    }).mouseCursor;
    return given;
  }

  /// A surface that looks like [own] in these states, and gets as small as
  /// [shrink] while it is pressed; [rim] adds the style's border and shadows.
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

/// Makes [child] smaller while it is [pressed].
class NothingShrink extends StatelessWidget {
  /// [child], which has the size [to] while it is [pressed].
  const NothingShrink({
    super.key,
    required this.pressed,
    this.to = 0.9,
    required this.child,
  });

  /// Whether it is pressed.
  final bool pressed;

  /// The size while it is pressed, as a share of its own.
  final double to;

  /// What gets smaller.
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

/// Text and icons in one colour.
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

/// Changes the colour of what is on a component halfway while its background
/// fades to another, so that it can be read all the time.
class NothingTurn extends StatefulWidget {
  /// What is on [part], which is chosen when [on].
  const NothingTurn({
    super.key,
    required this.part,
    required this.on,
    required this.builder,
  });

  /// The component in its states.
  final NothingPart part;

  /// Whether it is chosen.
  final bool on;

  /// Builds the content, with whether the background is that of a chosen one.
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

/// Text whose colour fades to a new one.
class NothingWords extends StatefulWidget {
  /// The text [child] in [style].
  const NothingWords({
    super.key,
    required this.style,
    this.turnsAtOnce = false,
    this.maxLines,
    this.textAlign,
    required this.child,
  });

  /// The text style; its colour is for icons too.
  final TextStyle style;

  /// Whether the colour changes at once, for a background that changes too.
  final bool turnsAtOnce;

  /// The greatest number of lines.
  final int? maxLines;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// The text.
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

/// Something that can be pressed, large enough for a finger.
class NothingPressable extends StatelessWidget {
  /// Something that can be pressed, built by [builder].
  const NothingPressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    required this.child,
  });

  /// The smallest size that can be pressed; null takes the app's.
  final Size? minSize;

  /// Where [child] is in a larger area that can be pressed.
  final AlignmentGeometry alignment;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RawTapTargetPadding(minSize: minSize, alignment: alignment, child: child);
}

/// The smallest height at which the content of a dialog or a sheet scrolls by
/// itself.
double nothingFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// One style from [layers] for a component inside another, without the
/// background and the corners.
NothingStyle nothingInnerStyle(List<NothingStyle?> layers) =>
    nothingItemStyle(RawStyle.layered(layers))!;

/// A copy of [style] without its background and its corners, for the rows in a
/// component.
NothingStyle? nothingItemStyle(NothingStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// A copy of [style] without its border and its shadows, for a component
/// without a box.
NothingStyle? nothingBoxlessStyle(NothingStyle? style) => style?.copyWith(
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);
