import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// One part at its states: its size, its style and what its states say.
class SpectrumPart {
  /// The part whose styles are [layers] (the first wins), in [states].
  SpectrumPart(
    BuildContext context,
    List<SpectrumStyle?> layers,
    this.states, {
    this.size = SpectrumSize.m,
  }) : theme = SpectrumTheme.of(context),
       look = RawStyleOf(layers, states),
       direction = Directionality.of(context);

  /// Its states.
  final Set<WidgetState> states;

  /// Its size.
  final SpectrumSize size;

  /// The theme round it.
  final SpectrumThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  SpectrumPart._still(SpectrumPart of)
    : states = of.states.difference(const {WidgetState.focused}),
      size = of.size,
      theme = of.theme,
      look = const RawStyleOf([], {}),
      direction = of.direction;

  /// It without its style and its ring: for a box or a mark on it that is drawn
  /// as itself.
  SpectrumPart get still => SpectrumPart._still(this);

  /// The colours.
  SpectrumColors get colors => theme.colors;

  /// The type.
  SpectrumTextTheme get type => theme.textTheme;

  /// The corners.
  SpectrumCorners get corners => theme.corners;

  /// A pointer's or a finger's scale.
  SpectrumScale get scale => type.scale;

  /// Whether a pointer uses it, and not a finger: all of it is a quarter
  /// smaller.
  bool get isMedium => scale == SpectrumScale.medium;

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

  /// Under a pointer, a press or with the keyboard's focus: one step stronger,
  /// the same for all three.
  bool get isActive => !isDisabled && (isHovered || isPressed || isFocused);

  /// [value] at the scale of this device.
  double px(double value) => value * scale.factor;

  /// How high a button or a field of this size is.
  double get height => px(size.height);

  /// How high it is round words as large as the reader asked for at [context].
  double heightOf(BuildContext context) =>
      height + math.max(0, MediaQuery.textScalerOf(context).scale(line) - line);

  /// How large the box of a check box of this size is.
  double get box => px(size.box);

  /// The room between an edge and the words of a tool or a field.
  double get edge => height * 3 / 8;

  /// The words of a control of this size.
  TextStyle get words => type.ui.of(size);

  /// The size of those words.
  double get em => words.fontSize!;

  /// How high a line of them is; an icon beside them is as large.
  double get line => em * words.height!;

  /// The room between an icon and the words after it.
  double get gap => em * (scale == SpectrumScale.medium ? 6 / 14 : 8 / 17);

  /// How much nearer to the edge an icon stands than words do.
  double get iconInset => em * 2 / 14;

  /// The room between a box or a switch and its words.
  double get boxGap => em * 10 / 14;

  /// The corner of a tool or a field of this size.
  double get radius => SpectrumCorners.at(corners.control, size);

  /// The colour of [ramp] at [step], the next step while it [isActive].
  Color step(SpectrumRamp ramp, int step) =>
      isActive ? ramp.after(step) : ramp[step];

  /// The words' colour at these states.
  Color get inkOwn => isDisabled
      ? colors.disabled
      : isActive
      ? colors.heading
      : colors.body;

  /// The colour of the line the style draws round the part: its side's, or its
  /// side colour.
  Color? get rimColor => look.side?.color ?? look.sideColor;

  /// How wide that line is; null where the style has no side.
  double? get rimWidth => switch (look.side) {
    null => null,
    BorderSide(style: BorderStyle.none) => 0,
    final side => side.width,
  };

  /// The line round the part in a border: the style's, or one of [width] in
  /// [own].
  BorderSide rimOr(Color own, {double width = 1}) => rimWidth == 0
      ? BorderSide.none
      : BorderSide(color: rimColor ?? own, width: rimWidth ?? width);

  /// [own] with the side and the shadows of the style alone, where a part puts
  /// the rest of it on by itself.
  SpectrumFace rimmed(SpectrumFace own) => own.copyWith(
    line: look.side?.color,
    lineWidth: rimWidth,
    // Round the box it would cover the shadows.
    lineOutside: look.side == null ? null : false,
    isRimmed: look.side == null ? null : true,
    shadows: look.shadows,
  );

  /// [own] with what the style gives, with [rim] its side and shadows too, and
  /// the ring of focus.
  SpectrumFace face(SpectrumFace own, {bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      focus: isFocused && !isDisabled ? true : null,
    );
    return rim ? rimmed(face) : face;
  }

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

  /// The pointer's shape over it: an arrow, as over every control of
  /// Spectrum's, and a hand over what [isLink], unless a style gives another.
  static MouseCursor cursor(
    List<SpectrumStyle?> layers, {
    bool enabled = true,
    bool isLink = false,
  }) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor ??
      (isLink && enabled ? SystemMouseCursors.click : SystemMouseCursors.basic);

  /// A piece with [own] as this part's face, which sinks under a press unless
  /// it does not [sinks], and changes at once unless it [fades]. Without the
  /// [rim] on a piece of a box, and on one that has none.
  Widget surface(
    SpectrumFace own, {
    bool sinks = true,
    bool fades = true,
    bool rim = true,
    Widget? child,
  }) {
    final piece = SpectrumSurface(
      face: face(own, rim: rim),
      fades: fades,
      child: child,
    );
    return sinks
        ? SpectrumSink(pressed: isPressed && !isDisabled, child: piece)
        : piece;
  }
}

/// Tells the button that opens a menu whether it is open: the button looks
/// pointed at for as long.
class SpectrumOpener extends InheritedWidget {
  /// [child] opens what [isOpen].
  const SpectrumOpener({super.key, required this.isOpen, required super.child});

  /// Whether the menu is open.
  final bool isOpen;

  /// [states] of the button at [context].
  static Set<WidgetState> statesOf(
    BuildContext context,
    Set<WidgetState> states,
  ) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumOpener>()?.isOpen ??
          false
      ? {
          ...states.difference(const {WidgetState.pressed}),
          WidgetState.hovered,
        }
      : states;

  @override
  bool updateShouldNotify(SpectrumOpener old) => old.isOpen != isOpen;
}

/// [style] in the weight [weight]. Not exported.
TextStyle spectrumWeight(TextStyle style, int weight) => style.copyWith(
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  fontVariations: style.fontVariations == null
      ? null
      : [FontVariation.weight(weight.toDouble())],
);

/// [child], which sinks by 2 under a press as if seen from close by: a small
/// piece gets smaller by more than a wide one.
class SpectrumSink extends StatefulWidget {
  /// Sinks [child] while it is [pressed].
  const SpectrumSink({super.key, required this.pressed, required this.child});

  /// Whether a finger or a pointer holds it.
  final bool pressed;

  /// What sinks.
  final Widget child;

  @override
  State<SpectrumSink> createState() => _SpectrumSinkState();
}

class _SpectrumSinkState extends State<SpectrumSink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    value: widget.pressed ? 1 : 0,
  );
  late final CurvedAnimation _depth = CurvedAnimation(
    parent: _clock,
    curve: spectrumEase,
    reverseCurve: spectrumEase.flipped,
  );

  @override
  void didUpdateWidget(SpectrumSink old) {
    super.didUpdateWidget(old);
    if (widget.pressed == old.pressed) return;
    if (rawReduceMotionOf(context)) {
      _clock.value = widget.pressed ? 1 : 0;
    } else {
      widget.pressed ? _clock.forward() : _clock.reverse();
    }
  }

  @override
  void dispose() {
    _depth.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Sink(depth: _depth, child: widget.child);
}

class _Sink extends SingleChildRenderObjectWidget {
  const _Sink({required this.depth, super.child});

  final Animation<double> depth;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSink(depth);

  @override
  void updateRenderObject(BuildContext context, _RenderSink box) =>
      box.depth = depth;
}

class _RenderSink extends RenderProxyBox {
  _RenderSink(this._depth);

  Animation<double> _depth;
  set depth(Animation<double> value) {
    if (value == _depth) return;
    if (attached) {
      _depth.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _depth = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _depth.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _depth.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_depth.value == 0) {
      layer = null;
      return super.paint(context, offset);
    }
    final near = math.max(math.max(size.height, size.width / 3), 24.0);
    final share = 1 - (1 - near / (near + 2)) * _depth.value;
    final middle = size.center(Offset.zero);
    layer = context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.identity()
        ..translateByDouble(middle.dx, middle.dy, 0, 1)
        ..scaleByDouble(share, share, 1, 1)
        ..translateByDouble(-middle.dx, -middle.dy, 0, 1),
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}

/// Words that change colour quickly, never at once.
class SpectrumWords extends StatefulWidget {
  /// [child] in [style].
  const SpectrumWords({
    super.key,
    required this.style,
    this.icon,
    this.iconSize,
    this.maxLines,
    this.textAlign,
    required this.child,
  });

  /// The words' style; its colour is the icons' too.
  final TextStyle style;

  /// The icons' colour, where it is another.
  final Color? icon;

  /// The icons' size.
  final double? iconSize;

  /// The most lines they take.
  final int? maxLines;

  /// How they stand.
  final TextAlign? textAlign;

  /// The words.
  final Widget child;

  @override
  State<SpectrumWords> createState() => _SpectrumWordsState();
}

class _SpectrumWordsState extends State<SpectrumWords> {
  SpectrumColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = SpectrumTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    return AnimatedDefaultTextStyle(
      duration: turned || RawMotionScope.of(context) == RawMotionMode.off
          ? Duration.zero
          : const Duration(milliseconds: 150),
      curve: spectrumEase,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(
            color: widget.icon ?? DefaultTextStyle.of(context).style.color,
            size: widget.iconSize,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A pressable part: its target at least what a finger or a pointer needs.
class SpectrumPressable extends StatelessWidget {
  /// A target round [child].
  const SpectrumPressable({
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
SpectrumStyle spectrumInnerStyle(List<SpectrumStyle?> layers) =>
    spectrumItemStyle(RawStyle.layered(layers))!;

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
SpectrumStyle? spectrumItemStyle(SpectrumStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);
