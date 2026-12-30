import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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

/// How sheets, masks and pages move: CSS's own `ease`.
const Curve weEase = Curves.ease;

/// 300 ms: a sheet, a mask, a toast.
const Duration weSlow = Duration(milliseconds: 300);

/// 200 ms: a page, a small piece.
const Duration weQuick = Duration(milliseconds: 200);

/// The room at both sides of a row and of a page.
const double weSide = 16;

/// How wide the thin lines are.
const double weLine = 0.5;

/// How much of a tick or a slider is left once it is off.
const double weOffShare = 0.3;

/// One part at its states: its style and what its states say.
class WePart {
  /// The part whose styles are [layers] (the first wins), in [states].
  WePart(BuildContext context, List<WeStyle?> layers, this.states)
    : theme = WeTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context);

  /// Its states.
  final Set<WidgetState> states;

  /// The theme round it.
  final WeThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// The colours.
  WeColors get colors => theme.colors;

  /// The type.
  WeTextTheme get type => theme.textTheme;

  /// The corners.
  WeCorners get corners => theme.corners;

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

  /// The height of a button.
  double get height => 48;

  /// The height of a small button, of a chip and of segments.
  double get smallHeight => 32;

  /// The height of a row with one line, of a field and of a menu's row.
  double get rowHeight => 56;

  /// How large an icon in a row is.
  double get iconSize => 24;

  /// What lies over a part under a pointer or while it is held: a quiet tone,
  /// then the grey of WeUI's rows. Null at rest.
  Color? get veil => isDisabled
      ? null
      : isPressed
      ? colors.line
      : isHovered
      ? colors.hover
      : null;

  /// The same for a filled button: a fifth of black while it is held.
  Color? get mask => isDisabled
      ? null
      : isPressed
      ? colors.mask
      : isHovered
      ? colors.hover
      : null;

  /// [color] with [veil] over it, for a piece whose words are not under it.
  Color over(Color color) => switch (veil) {
    final veil? => Color.alphaBlend(veil, color),
    _ => color,
  };

  /// [own] with the side and the shadows of the style alone, where a part puts
  /// the rest of it on by itself.
  WeFace rimmed(WeFace own) =>
      own.copyWith(rim: look.side, shadows: look.shadows);

  /// [own] with what the style gives, with [rim] its side and shadows too, and
  /// the line of focus.
  WeFace face(WeFace own, {bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      focus: isFocused && !isDisabled ? true : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The words' colour: the style's, or [own]; faint for a part that is off.
  Color ink(Color own) =>
      look.foregroundColor ?? (isDisabled ? colors.inkOff : own);

  /// An icon's colour: the style's, or [own]; faint for a part that is off.
  Color iconInk(Color own) =>
      look.iconColor ??
      look.foregroundColor ??
      (isDisabled ? colors.inkOff : own);

  /// The words' style: [own] with the style's over it, in [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The room inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it.
  static MouseCursor? cursor(List<WeStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A piece with [own] as this part's face; without the [rim] of the style on
  /// what is no box of its own.
  Widget surface(
    WeFace own, {
    Duration duration = Duration.zero,
    bool rim = true,
    Widget? child,
  }) => WeSurface(
    face: face(own, rim: rim),
    duration: duration,
    child: child,
  );
}

/// The ground of what is chosen among tabs. BG-COLOR-ACTIVE.
Color weActive(WeColors colors) =>
    colors.isDark ? const Color(0xFF373737) : const Color(0xFFECECEC);

/// A thin line between two things, as thin as a device can still show.
class WeHairline extends StatelessWidget {
  /// A line in [color].
  const WeHairline({
    super.key,
    this.color,
    this.direction = Axis.horizontal,
    this.inset = EdgeInsetsDirectional.zero,
  });

  /// Its colour; [WeColors.line] when null.
  final Color? color;

  /// Along the page or down it.
  final Axis direction;

  /// How far it stops before the sides.
  final EdgeInsetsGeometry inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: inset,
    // As long as its place, and nothing where that has no end.
    child: LimitedBox(
      maxWidth: direction == Axis.horizontal ? 0 : double.infinity,
      maxHeight: direction == Axis.vertical ? 0 : double.infinity,
      child: ColoredBox(
        color: color ?? WeTheme.of(context).colors.line,
        child: ConstrainedBox(
          constraints: BoxConstraints.expand(
            width: direction == Axis.vertical ? weLine : null,
            height: direction == Axis.horizontal ? weLine : null,
          ),
        ),
      ),
    ),
  );
}

/// Words and icons in one colour.
Widget weWords(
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

/// A pressable part: its target at least what a finger or a pointer needs.
class WePressable extends StatelessWidget {
  /// A target round [child].
  const WePressable({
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

/// Gives a low part the room a finger needs over and under it. A press there is
/// one on the nearest place of the part. Not exported.
class WeReach extends SingleChildRenderObjectWidget {
  /// Room round [child].
  const WeReach({super.key, required Widget super.child});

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

  Size _round(Size part, BoxConstraints constraints) =>
      constraints.constrain(Size(part.width, math.max(part.height, _least)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(_least, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(_least, super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) => _round(
    child!.getDryLayout(constraints.copyWith(minHeight: 0)),
    constraints,
  );

  @override
  void performLayout() {
    final part = child!
      ..layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    size = _round(part.size, constraints);
    (part.parentData! as BoxParentData).offset = Offset(
      0,
      (size.height - part.size.height) / 2,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final part = child!;
    final over = (part.parentData! as BoxParentData).offset.dy;
    final place = Offset(
      position.dx,
      (position.dy - over).clamp(0, math.max(0, part.size.height - 0.1)),
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(place),
      position: place,
      hitTest: (result, _) => part.hitTest(result, position: place),
    );
  }
}

/// The least height a dialog's or a sheet's content scrolls in by itself: a
/// field with its name, at the reader's text size.
double weFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// [layers] of a part as the one style of a part inside it, without the face
/// and the corner: the nearest value wins.
WeStyle weInnerStyle(List<WeStyle?> layers) =>
    weItemStyle(RawStyle.layered(layers))!;

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
WeStyle? weItemStyle(WeStyle? style) => style?.copyWith(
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
WeStyle? weBoxlessStyle(WeStyle? style) => style?.copyWith(
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// How high a field of one line is: a row's height, and more where the reader's
/// letters are larger. Not exported.
double weFieldHeight(BuildContext context, WePart part) {
  final words = part.theme.textTheme.body;
  return math.max(
    part.rowHeight,
    MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height! +
        32,
  );
}
