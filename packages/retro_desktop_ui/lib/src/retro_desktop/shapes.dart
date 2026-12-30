import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCorners, RawCornerBorder;

import 'behavior.dart' show RetroDesktopFocusRing;

/// An outline that is square, or has its corners cut off.
///
/// A [BorderRadiusDirectional] for [cuts] is mirrored where the text runs from right to left.
///
/// ```dart
/// const RetroDesktopBorder(cuts: BorderRadius.only(topLeft: Radius.circular(4), bottomRight: Radius.circular(4)))
/// ```
@immutable
class RetroDesktopBorder extends OutlinedBorder {
  /// An outline whose corners are cut by [cuts].
  const RetroDesktopBorder({super.side, this.cuts = BorderRadius.zero})
    : _cut = null;

  /// A square outline.
  const RetroDesktopBorder.square({super.side})
    : cuts = BorderRadius.zero,
      _cut = null;

  /// An outline whose corners are all cut by [cut].
  const RetroDesktopBorder.bevelled({super.side, double cut = 1})
    : cuts = BorderRadius.zero,
      // ignore: prefer_initializing_formals — the named parameter keeps its public name.
      _cut = cut;

  /// How much of each corner is cut off: the x of its radius. With [RetroDesktopBorder.bevelled] use [cut].
  final BorderRadiusGeometry cuts;

  final double? _cut;

  /// How much is cut off every corner, or the top left one if they differ.
  double get cut => _cut ?? cuts.resolve(TextDirection.ltr).topLeft.x;

  // Each corner's cut in [direction]: top left, top right, bottom right, bottom left.
  (double, double, double, double) _cuts(TextDirection? direction) {
    final c = _cut;
    if (c != null) return (c, c, c, c);
    final r = cuts.resolve(direction ?? TextDirection.ltr);
    return (
      math.max(0, r.topLeft.x),
      math.max(0, r.topRight.x),
      math.max(0, r.bottomRight.x),
      math.max(0, r.bottomLeft.x),
    );
  }

  bool get _square {
    final c = _cut;
    if (c != null) return c == 0;
    return cuts == BorderRadius.zero || cuts == BorderRadiusDirectional.zero;
  }

  @override
  EdgeInsetsGeometry get dimensions {
    final (a, b, c, d) = _cuts(null);
    return EdgeInsets.all(
      side.strokeInset + math.max(math.max(a, b), math.max(c, d)),
    );
  }

  @override
  RetroDesktopBorder copyWith({
    BorderSide? side,
    double? cut,
    BorderRadiusGeometry? cuts,
  }) {
    if (cuts != null) {
      return RetroDesktopBorder(side: side ?? this.side, cuts: cuts);
    }
    if (cut != null) {
      return RetroDesktopBorder.bevelled(side: side ?? this.side, cut: cut);
    }
    final c = _cut;
    return c != null
        ? RetroDesktopBorder.bevelled(side: side ?? this.side, cut: c)
        : RetroDesktopBorder(side: side ?? this.side, cuts: this.cuts);
  }

  @override
  RetroDesktopBorder scale(double t) {
    final c = _cut;
    return c != null
        ? RetroDesktopBorder.bevelled(
            side: side.scale(t),
            cut: math.max(0, c * t),
          )
        : RetroDesktopBorder(side: side.scale(t), cuts: cuts * t);
  }

  static Path _path(Rect rect, (double, double, double, double) cuts) {
    if (rect.isEmpty) {
      return Path();
    }
    final most = rect.shortestSide / 2;
    final (tl0, tr0, br0, bl0) = cuts;
    final tl = math.min(tl0, most), tr = math.min(tr0, most);
    final br = math.min(br0, most), bl = math.min(bl0, most);
    return Path()..addPolygon([
      Offset(rect.left + tl, rect.top),
      Offset(rect.right - tr, rect.top),
      Offset(rect.right, rect.top + tr),
      Offset(rect.right, rect.bottom - br),
      Offset(rect.right - br, rect.bottom),
      Offset(rect.left + bl, rect.bottom),
      Offset(rect.left, rect.bottom - bl),
      Offset(rect.left, rect.top + tl),
    ], true);
  }

  static (double, double, double, double) _map(
    (double, double, double, double) cuts,
    double Function(double) f,
  ) => (f(cuts.$1), f(cuts.$2), f(cuts.$3), f(cuts.$4));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, _cuts(textDirection));
  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(
    rect.deflate(side.strokeInset),
    _map(_cuts(textDirection), (c) => math.max(0, c - side.strokeInset)),
  );
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final cuts = _cuts(textDirection);
    if (side.width == 0) {
      canvas.drawPath(
        _path(rect, cuts),
        Paint()
          ..color = side.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0
          ..isAntiAlias = false,
      );
      return;
    }
    final outer = rect.inflate(side.strokeOutset);
    final inner = rect.deflate(side.strokeInset);
    final rim = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(
        // A square stays square outside; a cut's diagonal moves by √2 − 1.
        _path(
          outer,
          _map(
            cuts,
            (c) => c == 0
                ? 0
                : (c + side.strokeOutset * (math.sqrt2 - 1)).roundToDouble(),
          ),
        ),
        Offset.zero,
      )
      ..addPath(
        _path(inner, _map(cuts, (c) => math.max(0, c - side.strokeInset))),
        Offset.zero,
      );
    canvas.drawPath(
      rim,
      Paint()
        ..color = side.color
        ..isAntiAlias = false,
    );
  }

  static RetroDesktopBorder _lerp(
    RetroDesktopBorder a,
    RetroDesktopBorder b,
    double t,
  ) {
    final side = BorderSide.lerp(a.side, b.side, t);
    if (a._cut != null && b._cut != null) {
      return RetroDesktopBorder.bevelled(
        side: side,
        cut: math.max(0, lerpDouble(a._cut, b._cut, t)!),
      );
    }
    BorderRadiusGeometry of(RetroDesktopBorder x) =>
        x._cut != null ? BorderRadius.all(Radius.circular(x._cut)) : x.cuts;
    return RetroDesktopBorder(
      side: side,
      cuts: _nonNegative(BorderRadiusGeometry.lerp(of(a), of(b), t)!),
    );
  }

  // A curve that overshoots its end (an elastic one) lerps a cut past zero: it stays at zero.
  static BorderRadiusGeometry _nonNegative(BorderRadiusGeometry r) {
    Radius c(Radius x) => Radius.elliptical(math.max(0, x.x), math.max(0, x.y));
    return switch (r) {
      BorderRadius(
        :final topLeft,
        :final topRight,
        :final bottomLeft,
        :final bottomRight,
      ) =>
        BorderRadius.only(
          topLeft: c(topLeft),
          topRight: c(topRight),
          bottomLeft: c(bottomLeft),
          bottomRight: c(bottomRight),
        ),
      BorderRadiusDirectional(
        :final topStart,
        :final topEnd,
        :final bottomStart,
        :final bottomEnd,
      ) =>
        BorderRadiusDirectional.only(
          topStart: c(topStart),
          topEnd: c(topEnd),
          bottomStart: c(bottomStart),
          bottomEnd: c(bottomEnd),
        ),
      _ => r,
    };
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is RetroDesktopBorder) return _lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is RetroDesktopBorder) return _lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopBorder &&
      other.side == side &&
      other._cuts(TextDirection.ltr) == _cuts(TextDirection.ltr) &&
      other._cuts(TextDirection.rtl) == _cuts(TextDirection.rtl);
  @override
  int get hashCode => Object.hash(side, _cuts(TextDirection.ltr));

  @override
  String toString() => _cut != null
      ? '${objectRuntimeType(this, 'RetroDesktopBorder')}.bevelled($side, cut: $_cut)'
      : _square
      ? '${objectRuntimeType(this, 'RetroDesktopBorder')}.square($side)'
      : '${objectRuntimeType(this, 'RetroDesktopBorder')}($side, cuts: $cuts)';
}

/// The light and dark edges that make a button look raised.
///
/// [soft] is that of the Platinum appearance and [chiselled] that of Chisel.
///
/// ```dart
/// const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true)
/// ```
@immutable
class RetroDesktopBevel with Diagnosticable {
  /// Edges that are [depth] wide.
  const RetroDesktopBevel({
    this.depth = 1,
    this.hard = false,
    this.insetOnPress = false,
  });

  /// One light and one dark edge.
  static const RetroDesktopBevel soft = RetroDesktopBevel();

  /// Two light and two dark edges; a pressed button looks pushed in.
  static const RetroDesktopBevel chiselled = RetroDesktopBevel(
    hard: true,
    insetOnPress: true,
  );

  /// How wide each edge is.
  final double depth;

  /// Whether there are two edges on each side, without an outline.
  final bool hard;

  /// Whether a pressed button looks pushed in and its label moves.
  final bool insetOnPress;

  /// A copy with the given values replaced.
  RetroDesktopBevel copyWith({double? depth, bool? hard, bool? insetOnPress}) =>
      RetroDesktopBevel(
        depth: depth ?? this.depth,
        hard: hard ?? this.hard,
        insetOnPress: insetOnPress ?? this.insetOnPress,
      );

  /// Between [a] and [b] at [t].
  static RetroDesktopBevel lerp(
    RetroDesktopBevel a,
    RetroDesktopBevel b,
    double t,
  ) => RetroDesktopBevel(
    depth: math.max(0, lerpDouble(a.depth, b.depth, t)!),
    hard: t < .5 ? a.hard : b.hard,
    insetOnPress: t < .5 ? a.insetOnPress : b.insetOnPress,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopBevel &&
      other.depth == depth &&
      other.hard == hard &&
      other.insetOnPress == insetOnPress;
  @override
  int get hashCode => Object.hash(depth, hard, insetOnPress);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('depth', depth, defaultValue: 1))
      ..add(FlagProperty('hard', value: hard, ifTrue: 'hard'))
      ..add(
        FlagProperty(
          'insetOnPress',
          value: insetOnPress,
          ifTrue: 'inset on press',
        ),
      );
  }
}

/// The background of an active window's title bar.
enum RetroDesktopTitleFinish {
  /// Thin lines, as in the Platinum appearance.
  pinstripes,

  /// The accent colour, as in the Chisel appearance.
  band,

  /// A gradient from the accent colour to a lighter one.
  gradient,

  /// A pattern of dots in the accent colour.
  dither,

  /// Grey, with nothing on it.
  plain,
}

/// The buttons of a window's title bar.
enum RetroDesktopTitleControls {
  /// Small boxes: close at the start, the others at the end, as in the Platinum appearance.
  boxes,

  /// Raised buttons at the end, with close as the last, as in the Chisel appearance.
  buttons,
}

/// How the title bars of windows look.
///
/// ```dart
/// const RetroDesktopTitleBar(finish: RetroDesktopTitleFinish.gradient, centerTitle: false, controls: RetroDesktopTitleControls.buttons)
/// RetroDesktopTitleBar(finish: RetroDesktopTitleFinish.band, color: RetroDesktopTheme.of(context).colors.highlight)
/// ```
@immutable
class RetroDesktopTitleBar with Diagnosticable {
  /// A title bar like that of the Platinum appearance, except for what you set.
  const RetroDesktopTitleBar({
    this.finish = RetroDesktopTitleFinish.pinstripes,
    this.centerTitle = true,
    this.controls = RetroDesktopTitleControls.boxes,
    this.color,
    this.inactiveColor,
    this.textColor,
    this.inactiveTextColor,
  });

  /// That of the Platinum appearance: thin lines, the title in the middle and small boxes.
  static const RetroDesktopTitleBar platinum = RetroDesktopTitleBar();

  /// That of the Chisel appearance: a colour, the title at the start and three buttons.
  static const RetroDesktopTitleBar chisel = RetroDesktopTitleBar(
    finish: RetroDesktopTitleFinish.band,
    centerTitle: false,
    controls: RetroDesktopTitleControls.buttons,
  );

  /// The background while the window is active.
  final RetroDesktopTitleFinish finish;

  /// Whether the title is in the middle, and not at the start.
  final bool centerTitle;

  /// The buttons.
  final RetroDesktopTitleControls controls;

  /// The colour while the window is active; null takes the accent colour. Only for a [finish] that is a colour or a
  /// gradient.
  final Color? color;

  /// The colour while the window isn't active; null takes a dark grey. Only for a [finish] that is a colour or a
  /// gradient.
  final Color? inactiveColor;

  /// The colour of the title on [color]; null takes black or white, whichever can be read.
  final Color? textColor;

  /// The colour of the title on [inactiveColor]; null takes one that can be read.
  final Color? inactiveTextColor;

  /// Whether the title bar of an active window has a colour or a gradient.
  bool get highlighted =>
      finish == RetroDesktopTitleFinish.band ||
      finish == RetroDesktopTitleFinish.gradient;

  /// A copy with the given values replaced.
  RetroDesktopTitleBar copyWith({
    RetroDesktopTitleFinish? finish,
    bool? centerTitle,
    RetroDesktopTitleControls? controls,
    Color? color,
    Color? inactiveColor,
    Color? textColor,
    Color? inactiveTextColor,
  }) => RetroDesktopTitleBar(
    finish: finish ?? this.finish,
    centerTitle: centerTitle ?? this.centerTitle,
    controls: controls ?? this.controls,
    color: color ?? this.color,
    inactiveColor: inactiveColor ?? this.inactiveColor,
    textColor: textColor ?? this.textColor,
    inactiveTextColor: inactiveTextColor ?? this.inactiveTextColor,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopTitleBar &&
      other.finish == finish &&
      other.centerTitle == centerTitle &&
      other.controls == controls &&
      other.color == color &&
      other.inactiveColor == inactiveColor &&
      other.textColor == textColor &&
      other.inactiveTextColor == inactiveTextColor;
  @override
  int get hashCode => Object.hash(
    finish,
    centerTitle,
    controls,
    color,
    inactiveColor,
    textColor,
    inactiveTextColor,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RetroDesktopTitleFinish>('finish', finish))
      ..add(
        FlagProperty(
          'centerTitle',
          value: centerTitle,
          ifTrue: 'centred',
          ifFalse: 'at the start',
        ),
      )
      ..add(EnumProperty<RetroDesktopTitleControls>('controls', controls))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('inactiveColor', inactiveColor, defaultValue: null))
      ..add(ColorProperty('textColor', textColor, defaultValue: null))
      ..add(
        ColorProperty(
          'inactiveTextColor',
          inactiveTextColor,
          defaultValue: null,
        ),
      );
  }
}

/// What a `RetroDesktopCircularProgressIndicator` without a value shows.
enum RetroDesktopBusyMark {
  /// A wristwatch, as in the Platinum appearance.
  watch,

  /// An hourglass, as in the Chisel appearance.
  hourglass,
}

/// Where a scroll bar has arrows.
enum RetroDesktopScrollArrows {
  /// One at each end.
  split,

  /// Both at the bottom, or at the end.
  together,

  /// Nowhere.
  none,
}

/// How the components are drawn: corners, edges, title bars and the focus ring.
///
/// [platinum], the default, is like a Mac of the late nineties and [chisel] like a PC of that time. Make one of your
/// own, or change a single thing in the theme, such as `RetroDesktopThemeData(bevel: ...)`.
///
/// ```dart
/// RetroDesktopAppearance.platinum.copyWith(titleBar: RetroDesktopTitleBar.chisel)
/// ```
@immutable
class RetroDesktopAppearance with Diagnosticable {
  /// An appearance like [platinum], except for what you set.
  const RetroDesktopAppearance({
    required this.name,
    this.shapes = RetroDesktopShapes.platinum,
    this.bevel = RetroDesktopBevel.soft,
    this.focus = RetroDesktopFocusRing.platinum,
    this.titleBar = RetroDesktopTitleBar.platinum,
    this.busy = RetroDesktopBusyMark.watch,
    this.scrollArrows = RetroDesktopScrollArrows.none,
  });

  /// Square corners, hard edges, a dotted focus ring, an hourglass, and title bars in the accent colour.
  static const RetroDesktopAppearance chisel = RetroDesktopAppearance(
    name: 'chisel',
    shapes: RetroDesktopShapes.chisel,
    bevel: RetroDesktopBevel.chiselled,
    focus: RetroDesktopFocusRing.chisel,
    titleBar: RetroDesktopTitleBar.chisel,
    busy: RetroDesktopBusyMark.hourglass,
  );

  /// Rounded buttons, soft edges, a focus ring around the control, a wristwatch, and title bars with thin lines. It is
  /// the default.
  static const RetroDesktopAppearance platinum = RetroDesktopAppearance(
    name: 'platinum',
  );

  /// Both appearances.
  static const List<RetroDesktopAppearance> values = [chisel, platinum];

  /// Its name, for a list to choose from.
  final String name;

  /// The outlines of the components.
  final RetroDesktopShapes shapes;

  /// The edges of buttons, panels and fields.
  final RetroDesktopBevel bevel;

  /// The focus ring.
  final RetroDesktopFocusRing focus;

  /// The title bars of windows.
  final RetroDesktopTitleBar titleBar;

  /// What an indicator without a value shows.
  final RetroDesktopBusyMark busy;

  /// Where a scroll bar has arrows.
  final RetroDesktopScrollArrows scrollArrows;

  /// A copy with the given values replaced.
  RetroDesktopAppearance copyWith({
    String? name,
    RetroDesktopShapes? shapes,
    RetroDesktopBevel? bevel,
    RetroDesktopFocusRing? focus,
    RetroDesktopTitleBar? titleBar,
    RetroDesktopBusyMark? busy,
    RetroDesktopScrollArrows? scrollArrows,
  }) => RetroDesktopAppearance(
    name: name ?? this.name,
    shapes: shapes ?? this.shapes,
    bevel: bevel ?? this.bevel,
    focus: focus ?? this.focus,
    titleBar: titleBar ?? this.titleBar,
    busy: busy ?? this.busy,
    scrollArrows: scrollArrows ?? this.scrollArrows,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopAppearance &&
      other.name == name &&
      other.shapes == shapes &&
      other.bevel == bevel &&
      other.focus == focus &&
      other.titleBar == titleBar &&
      other.busy == busy &&
      other.scrollArrows == scrollArrows;
  @override
  int get hashCode =>
      Object.hash(name, shapes, bevel, focus, titleBar, busy, scrollArrows);

  @override
  String toStringShort() => 'RetroDesktopAppearance($name)';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DiagnosticsProperty<RetroDesktopShapes>('shapes', shapes))
      ..add(DiagnosticsProperty<RetroDesktopBevel>('bevel', bevel))
      ..add(DiagnosticsProperty<RetroDesktopFocusRing>('focus', focus))
      ..add(DiagnosticsProperty<RetroDesktopTitleBar>('titleBar', titleBar))
      ..add(EnumProperty<RetroDesktopBusyMark>('busy', busy))
      ..add(
        EnumProperty<RetroDesktopScrollArrows>('scrollArrows', scrollArrows),
      );
  }
}

/// The outlines of a theme's components.
///
/// Each appearance has its own. Set others with `RetroDesktopThemeData(shapes: ...)`, or for one component with its
/// style. Any [OutlinedBorder] can be used.
///
/// ```dart
/// RetroDesktopShapes.platinum.copyWith(button: const StadiumBorder())
/// ```
@immutable
class RetroDesktopShapes with Diagnosticable {
  /// Outlines; those you don't give are square, except for [radio].
  const RetroDesktopShapes({
    this.small = const RetroDesktopBorder.square(),
    this.medium = const RetroDesktopBorder.square(),
    this.large = const RetroDesktopBorder.square(),
    this.full = const RetroDesktopBorder.square(),
    OutlinedBorder? button,
    this.radio = const CircleBorder(),
  }) : _buttonShape = button;

  /// Those of the Platinum appearance: rounded buttons, and all else square.
  static const RetroDesktopShapes platinum = RetroDesktopShapes(
    button: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
  );

  /// Those of the Chisel appearance: all square, except for [radio].
  static const RetroDesktopShapes chisel = RetroDesktopShapes();

  /// Those of [appearance].
  static RetroDesktopShapes forAppearance(RetroDesktopAppearance appearance) =>
      appearance.shapes;

  /// That of fields, checkboxes and other small controls.
  final OutlinedBorder small;

  /// That of cards and frames.
  final OutlinedBorder medium;

  /// That of windows and dialogs.
  final OutlinedBorder large;

  /// That of small marks, such as badges and dots.
  final OutlinedBorder full;

  final OutlinedBorder? _buttonShape;

  /// That of buttons, chips and segments; it is [small] unless you give one.
  OutlinedBorder get button => _buttonShape ?? small;

  /// That of radio buttons.
  final OutlinedBorder radio;

  /// The radius of a [RawCorner]: 0, 2, 4, 6, 8 or 12, and for `full` half of the shorter side.
  static double cornerRadius(RawCorner step) => switch (step) {
    RawCorner.none => 0,
    RawCorner.extraSmall => 2,
    RawCorner.small => 4,
    RawCorner.medium => 6,
    RawCorner.large => 8,
    RawCorner.extraLarge => 12,
    RawCorner.full => double.infinity,
  };

  /// The outline for a control of your own that has a style: [shape], or [fallback] without one, with the [radius] or
  /// the [corners] of the style.
  ///
  /// ```dart
  /// RetroDesktopTheme.of(context).shapes.styled(null, RetroDesktopTheme.of(context).shapes.button, corners: const RawCorners(topStart: RawCorner.large))
  /// ```
  OutlinedBorder styled(
    OutlinedBorder? shape,
    OutlinedBorder fallback, {
    BorderRadiusGeometry? radius,
    RawCorners? corners,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    // A shape wins over a radius, a radius over corners (RawStyle's order).
    if (shape == null && radius != null) return withRadius(fallback, radius);
    final drawn = shape ?? fallback;
    if (corners == null || corners.isEmpty) return drawn;
    return withCorners(drawn, corners, textDirection: textDirection);
  }

  /// [outline] with other corners of the same kind: cut, or rounded by [radius].
  static OutlinedBorder withRadius(
    OutlinedBorder outline,
    BorderRadiusGeometry radius,
  ) => switch (outline) {
    RetroDesktopBorder() => RetroDesktopBorder(
      side: outline.side,
      cuts: radius,
    ),
    RoundedRectangleBorder() => outline.copyWith(borderRadius: radius),
    RawCornerBorder() => outline.copyWith(borderRadius: radius, full: false),
    _ => RoundedRectangleBorder(side: outline.side, borderRadius: radius),
  };

  /// [outline] with the corners that [corners] names changed, and the others as they are.
  static OutlinedBorder withCorners(
    OutlinedBorder outline,
    RawCorners corners, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final rtl = textDirection == TextDirection.rtl;
    // Start and end follow the text direction.
    final (RawCorner? tl, RawCorner? tr, RawCorner? bl, RawCorner? br) = rtl
        ? (
            corners.topEnd,
            corners.topStart,
            corners.bottomEnd,
            corners.bottomStart,
          )
        : (
            corners.topStart,
            corners.topEnd,
            corners.bottomStart,
            corners.bottomEnd,
          );
    Radius at(RawCorner? step, Radius own) =>
        step == null ? own : Radius.circular(cornerRadius(step));
    switch (outline) {
      case RetroDesktopBorder():
        final (a, b, c, d) = outline._cuts(textDirection);
        return RetroDesktopBorder(
          side: outline.side,
          cuts: BorderRadius.only(
            topLeft: at(tl, Radius.circular(a)),
            topRight: at(tr, Radius.circular(b)),
            bottomRight: at(br, Radius.circular(c)),
            bottomLeft: at(bl, Radius.circular(d)),
          ),
        );
      case RoundedRectangleBorder(:final borderRadius):
        final r = borderRadius.resolve(textDirection);
        return outline.copyWith(
          borderRadius: BorderRadius.only(
            topLeft: at(tl, r.topLeft),
            topRight: at(tr, r.topRight),
            bottomRight: at(br, r.bottomRight),
            bottomLeft: at(bl, r.bottomLeft),
          ),
        );
      // An app's corner border keeps its corner styles; a stadium stays round.
      case RawCornerBorder(full: true):
        return outline;
      case RawCornerBorder(:final borderRadius):
        final r = borderRadius.resolve(textDirection);
        return outline.copyWith(
          borderRadius: BorderRadius.only(
            topLeft: at(tl, r.topLeft),
            topRight: at(tr, r.topRight),
            bottomRight: at(br, r.bottomRight),
            bottomLeft: at(bl, r.bottomLeft),
          ),
        );
      default:
        return RoundedRectangleBorder(
          side: outline.side,
          borderRadius: BorderRadius.only(
            topLeft: at(tl, Radius.zero),
            topRight: at(tr, Radius.zero),
            bottomRight: at(br, Radius.zero),
            bottomLeft: at(bl, Radius.zero),
          ),
        );
    }
  }

  /// [shape] on whole pixels, or [fallback] for an outline that can't be drawn that way, such as a `StadiumBorder`.
  ///
  /// No component uses it: they draw your outline as it is. A cut is at most 2, a radius at most 8, and in the Chisel
  /// appearance round corners are square.
  ///
  /// ```dart
  /// RetroDesktopTheme.of(context).shapes.onGrid(const StadiumBorder(), RetroDesktopTheme.of(context).shapes.small)
  /// ```
  OutlinedBorder onGrid(OutlinedBorder? shape, OutlinedBorder fallback) {
    if (shape == null) return fallback;
    final side = shape.side.width > 2
        ? shape.side.copyWith(width: 2)
        : shape.side;
    switch (shape) {
      case RetroDesktopBorder():
        double grid(double c) => c.roundToDouble().clamp(0, 2);
        final c = shape._cut;
        if (c != null) {
          return RetroDesktopBorder.bevelled(side: side, cut: grid(c));
        }
        final (a, b, d, e) = shape._cuts(TextDirection.ltr);
        return RetroDesktopBorder(
          side: side,
          cuts: BorderRadius.only(
            topLeft: Radius.circular(grid(a)),
            topRight: Radius.circular(grid(b)),
            bottomRight: Radius.circular(grid(d)),
            bottomLeft: Radius.circular(grid(e)),
          ),
        );
      case CircleBorder():
        return shape.copyWith(side: side);
      case RoundedRectangleBorder(:final borderRadius):
        final r = borderRadius.resolve(TextDirection.ltr);
        final corners = [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight];
        if (corners.every((c) => c.x <= .5 && c.y <= .5)) {
          return RetroDesktopBorder.square(side: side);
        }
        if (corners.any((c) => c.x > 8 || c.y > 8)) {
          return fallback.copyWith(side: side);
        }
        if (button is! RoundedRectangleBorder) {
          return RetroDesktopBorder.square(side: side);
        }
        bool whole(double v) => v == v.roundToDouble();
        if (corners.every((c) => whole(c.x) && whole(c.y))) {
          return shape.copyWith(side: side);
        }
        Radius snap(Radius c) => Radius.circular(c.x.roundToDouble());
        return shape.copyWith(
          side: side,
          borderRadius: BorderRadius.only(
            topLeft: snap(r.topLeft),
            topRight: snap(r.topRight),
            bottomLeft: snap(r.bottomLeft),
            bottomRight: snap(r.bottomRight),
          ),
        );
      default:
        return fallback.copyWith(side: side);
    }
  }

  /// The radius for the track of a Flutter `Scrollbar`.
  Radius get scrollbarTrackRadius => switch (full) {
    StadiumBorder() || CircleBorder() => const Radius.circular(3),
    RoundedRectangleBorder(:final borderRadius) =>
      borderRadius.resolve(TextDirection.ltr).topLeft,
    final RetroDesktopBorder b => Radius.circular(b.cut),
    _ => Radius.zero,
  };

  /// The outline that is [amount] inside [outline], with corners that fit it.
  static OutlinedBorder inset(
    OutlinedBorder outline,
    double amount, {
    TextDirection textDirection = TextDirection.ltr,
  }) => _offset(outline, -amount, textDirection);

  /// The outline that is [amount] outside [outline], with corners that fit it, such as for a focus ring.
  static OutlinedBorder outset(
    OutlinedBorder outline,
    double amount, {
    TextDirection textDirection = TextDirection.ltr,
  }) => _offset(outline, amount, textDirection);

  /// [inner], or [minimum] if the corners of [inner] are less round.
  static OutlinedBorder atLeast(
    OutlinedBorder inner,
    OutlinedBorder minimum, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    if (inner is! RoundedRectangleBorder ||
        minimum is! RoundedRectangleBorder) {
      return inner;
    }
    final have = inner.borderRadius.resolve(textDirection);
    final want = minimum.borderRadius.resolve(textDirection);
    Radius most(Radius a, Radius b) =>
        Radius.elliptical(math.max(a.x, b.x), math.max(a.y, b.y));
    return inner.copyWith(
      side: BorderSide.none,
      borderRadius: BorderRadius.only(
        topLeft: most(have.topLeft, want.topLeft),
        topRight: most(have.topRight, want.topRight),
        bottomLeft: most(have.bottomLeft, want.bottomLeft),
        bottomRight: most(have.bottomRight, want.bottomRight),
      ),
    );
  }

  /// [outline] with square corners at the bottom, for something at the bottom of the screen.
  static OutlinedBorder topOnly(
    OutlinedBorder outline, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    if (outline is! RoundedRectangleBorder) return outline;
    final r = outline.borderRadius.resolve(textDirection);
    return outline.copyWith(
      borderRadius: BorderRadius.only(topLeft: r.topLeft, topRight: r.topRight),
    );
  }

  static OutlinedBorder _offset(
    OutlinedBorder outline,
    double amount,
    TextDirection textDirection,
  ) {
    if (outline is RoundedRectangleBorder) {
      final radius = outline.borderRadius.resolve(textDirection);
      Radius move(Radius value) => value == Radius.zero
          ? Radius.zero
          : Radius.elliptical(
              math.max(0, value.x + amount),
              math.max(0, value.y + amount),
            );
      return outline.copyWith(
        side: BorderSide.none,
        borderRadius: BorderRadius.only(
          topLeft: move(radius.topLeft),
          topRight: move(radius.topRight),
          bottomLeft: move(radius.bottomLeft),
          bottomRight: move(radius.bottomRight),
        ),
      );
    }
    if (outline is RetroDesktopBorder) {
      if (outline._square) return outline.copyWith(side: BorderSide.none);
      // Whole pixels: each cut is drawn on the pixel grid.
      double move(double c) => c == 0
          ? 0
          : math.max(0, (c + amount * (math.sqrt2 - 1)).roundToDouble());
      final c = outline._cut;
      if (c != null) {
        return RetroDesktopBorder.bevelled(cut: move(c));
      }
      final (tl, tr, br, bl) = outline._cuts(textDirection);
      return RetroDesktopBorder(
        cuts: BorderRadius.only(
          topLeft: Radius.circular(move(tl)),
          topRight: Radius.circular(move(tr)),
          bottomRight: Radius.circular(move(br)),
          bottomLeft: Radius.circular(move(bl)),
        ),
      );
    }
    // Any other corner with a size, an app's own cut or notch, moves with the
    // sides too; a capsule, a circle and a star stay.
    if (outline is BeveledRectangleBorder || outline is RawCornerBorder) {
      return RawCornerBorder.maybeFrom(outline)!
          .copyWith(side: BorderSide.none)
          .outset(EdgeInsets.all(amount));
    }
    return outline.copyWith(side: BorderSide.none);
  }

  /// A copy with the given values replaced.
  RetroDesktopShapes copyWith({
    OutlinedBorder? small,
    OutlinedBorder? medium,
    OutlinedBorder? large,
    OutlinedBorder? full,
    OutlinedBorder? button,
    OutlinedBorder? radio,
  }) => RetroDesktopShapes(
    small: small ?? this.small,
    medium: medium ?? this.medium,
    large: large ?? this.large,
    full: full ?? this.full,
    button: button ?? _buttonShape,
    radio: radio ?? this.radio,
  );

  /// Between [a] and [b] at [t].
  static RetroDesktopShapes lerp(
    RetroDesktopShapes a,
    RetroDesktopShapes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    OutlinedBorder mix(OutlinedBorder x, OutlinedBorder y) =>
        OutlinedBorder.lerp(x, y, t) ?? (t < .5 ? x : y);
    return RetroDesktopShapes(
      small: mix(a.small, b.small),
      medium: mix(a.medium, b.medium),
      large: mix(a.large, b.large),
      full: mix(a.full, b.full),
      button: a._buttonShape == null && b._buttonShape == null
          ? null
          : mix(a.button, b.button),
      radio: mix(a.radio, b.radio),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopShapes &&
      other.small == small &&
      other.medium == medium &&
      other.large == large &&
      other.full == full &&
      other.button == button &&
      other.radio == radio;
  @override
  int get hashCode => Object.hash(small, medium, large, full, button, radio);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OutlinedBorder>('small', small))
      ..add(DiagnosticsProperty<OutlinedBorder>('medium', medium))
      ..add(DiagnosticsProperty<OutlinedBorder>('large', large))
      ..add(DiagnosticsProperty<OutlinedBorder>('full', full))
      ..add(DiagnosticsProperty<OutlinedBorder>('button', button))
      ..add(DiagnosticsProperty<OutlinedBorder>('radio', radio));
  }
}
