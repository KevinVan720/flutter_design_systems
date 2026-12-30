/// A box that fades from one state to the next.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A [Container] whose colours, border and shadow fade to new values. With
/// Reduce Motion on, they change at once.
class MinimalAnimatedBox extends StatelessWidget {
  /// A box with [decoration], its text in [foregroundColor].
  const MinimalAnimatedBox({
    super.key,
    this.decoration,
    this.foregroundDecoration,
    this.foregroundColor,
    this.width,
    this.height,
    this.constraints,
    this.padding,
    this.alignment,
    this.duration,
    this.clipBehavior = Clip.none,
    required this.builder,
  });

  /// The background, border and shadow.
  final Decoration? decoration;

  /// What is painted over the content.
  final Decoration? foregroundDecoration;

  /// The colour for the text and icon, passed to [builder].
  final Color? foregroundColor;

  /// The box's width.
  final double? width;

  /// The box's height.
  final double? height;

  /// The box's constraints.
  final BoxConstraints? constraints;

  /// The padding inside the box.
  final EdgeInsetsGeometry? padding;

  /// Where the content stands in the box; null fills it.
  final AlignmentGeometry? alignment;

  /// How long a change takes; [MinimalMotion.base] when null.
  final Duration? duration;

  /// Whether the content is cut off at the box's shape.
  final Clip clipBehavior;

  /// Builds the content with the colour of the moment.
  final Widget Function(BuildContext context, Color? foregroundColor) builder;

  @override
  Widget build(BuildContext context) => _FaceMotion(
    face: this,
    duration: context.minimalStill
        ? Duration.zero
        : (duration ?? MinimalMotion.of(context).base),
    curve: MinimalMotion.of(context).curve,
  );
}

class _FaceMotion extends ImplicitlyAnimatedWidget {
  const _FaceMotion({required this.face, required super.duration, super.curve});

  final MinimalAnimatedBox face;

  @override
  AnimatedWidgetBaseState<_FaceMotion> createState() => _FaceMotionState();
}

class _FaceMotionState extends AnimatedWidgetBaseState<_FaceMotion> {
  DecorationTween? _decoration;
  DecorationTween? _foreground;
  ColorTween? _ink;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    final face = widget.face;
    _decoration = visitor(
      _decoration,
      face.decoration,
      (value) => DecorationTween(begin: value as Decoration),
    ) as DecorationTween?;
    _foreground = visitor(
      _foreground,
      face.foregroundDecoration,
      (value) => DecorationTween(begin: value as Decoration),
    ) as DecorationTween?;
    _ink = visitor(
      _ink,
      face.foregroundColor,
      (value) => ColorTween(begin: value as Color),
    ) as ColorTween?;
  }

  /// [d], or nothing at all when it is only a transparent colour.
  static Decoration? _visible(Decoration? d) =>
      d is BoxDecoration &&
          (d.color == null || d.color!.a == 0) &&
          d.border == null &&
          d.boxShadow == null &&
          d.gradient == null &&
          d.image == null
      ? const _Clear()
      : d;

  @override
  Widget build(BuildContext context) {
    final face = widget.face;
    return Container(
      width: face.width,
      height: face.height,
      constraints: face.constraints,
      padding: face.padding,
      alignment: face.alignment,
      // A clipping face keeps its decoration: the clip is its outline.
      decoration: face.clipBehavior == Clip.none
          ? _visible(_decoration?.evaluate(animation))
          : _decoration?.evaluate(animation),
      foregroundDecoration: _visible(_foreground?.evaluate(animation)),
      clipBehavior: face.clipBehavior,
      child: face.builder(
        context,
        _ink?.evaluate(animation) ?? face.foregroundColor,
      ),
    );
  }
}

// Paints nothing and lets a press through.
class _Clear extends Decoration {
  const _Clear();

  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      false;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _ClearPainter();
}

class _ClearPainter extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {}
}
