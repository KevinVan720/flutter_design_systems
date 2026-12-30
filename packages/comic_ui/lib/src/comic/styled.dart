// How a styled part reads its style and draws its shape: the layers in order, and a shape that animates to each new
// one, as a Material 3 button's does when a state changes it.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'press.dart' show comicDisabledScreen, comicDisabledFillScreen;
import 'theme.dart';
import 'parts/style_guard.dart' show ComicAnsweredSide;

/// [shape] made smaller by [inset] on all sides, for something inside it. Its
/// corners become less round by the same amount.
///
/// ```dart
/// comicInsetShape(theme.shapes.medium, 3)
/// ```
OutlinedBorder comicInsetShape(OutlinedBorder shape, double inset) {
  BorderRadiusGeometry less(BorderRadiusGeometry given) {
    Radius corner(Radius r) =>
        Radius.elliptical(math.max(0, r.x - inset), math.max(0, r.y - inset));
    final radius = given.resolve(TextDirection.ltr);
    return given is BorderRadiusDirectional
        ? BorderRadiusDirectional.only(
            topStart: corner(radius.topLeft),
            topEnd: corner(radius.topRight),
            bottomStart: corner(radius.bottomLeft),
            bottomEnd: corner(radius.bottomRight),
          )
        : BorderRadius.only(
            topLeft: corner(radius.topLeft),
            topRight: corner(radius.topRight),
            bottomLeft: corner(radius.bottomLeft),
            bottomRight: corner(radius.bottomRight),
          );
  }

  return switch (shape) {
    RoundedRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    BeveledRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    ContinuousRectangleBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    RoundedSuperellipseBorder(:final borderRadius) => shape.copyWith(
      borderRadius: less(borderRadius),
    ),
    _ => shape,
  };
}

/// [shape] with corners of at most [most]. Shapes other than a rounded
/// rectangle stay as they are.
///
/// ```dart
/// comicCappedShape(theme.shapes.small, 7)
/// ```
OutlinedBorder comicCappedShape(OutlinedBorder shape, double most) {
  if (shape is! RoundedRectangleBorder) return shape;
  final r = shape.borderRadius.resolve(TextDirection.ltr);
  final largest = [
    r.topLeft.x,
    r.topRight.x,
    r.bottomLeft.x,
    r.bottomRight.x,
  ].reduce(math.max);
  return largest <= most ? shape : comicInsetShape(shape, largest - most);
}

/// [shape] made larger by [gap] on all sides, for a line around it. Round
/// corners grow by the same amount, square ones stay square.
///
/// ```dart
/// comicOutsetShape(theme.shapes.small, theme.focus.gap)
/// ```
OutlinedBorder comicOutsetShape(OutlinedBorder shape, double gap) {
  if (shape is RoundedRectangleBorder) {
    Radius corner(Radius r) =>
        Radius.elliptical(r.x <= 0 ? 0 : r.x + gap, r.y <= 0 ? 0 : r.y + gap);
    final radius = shape.borderRadius.resolve(TextDirection.ltr);
    return shape.copyWith(
      borderRadius: shape.borderRadius is BorderRadiusDirectional
          ? BorderRadiusDirectional.only(
              topStart: corner(radius.topLeft),
              topEnd: corner(radius.topRight),
              bottomStart: corner(radius.bottomLeft),
              bottomEnd: corner(radius.bottomRight),
            )
          : BorderRadius.only(
              topLeft: corner(radius.topLeft),
              topRight: corner(radius.topRight),
              bottomLeft: corner(radius.bottomLeft),
              bottomRight: corner(radius.bottomRight),
            ),
    );
  }
  return shape;
}

/// Builds [builder] with [shape] and animates it when it changes. With Reduce
/// Motion on, it changes at once.
///
/// ```dart
/// AnimatedComicShape(
///   shape: pressed ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))) : const RoundedRectangleBorder(),
///   builder: (context, shape) => DecoratedBox(
///     decoration: ShapeDecoration(color: fill, shape: shape!),
///   ),
/// )
/// ```
class AnimatedComicShape extends StatelessWidget {
  /// Animates to [shape] whenever it changes.
  const AnimatedComicShape({
    super.key,
    required this.shape,
    required this.builder,
  });

  /// The current shape; when null, [builder] gets null.
  final OutlinedBorder? shape;

  /// Builds the widget with the shape at this moment.
  final Widget Function(BuildContext context, OutlinedBorder? shape) builder;

  @override
  Widget build(BuildContext context) {
    final shape = this.shape;
    if (shape == null) return builder(context, null);
    final motion = ComicMotion.of(context);
    return TweenAnimationBuilder<ShapeBorder?>(
      tween: _ShapeTween(end: shape),
      duration: motion.state,
      curve: motion.standard,
      builder: (context, now, _) =>
          builder(context, now is OutlinedBorder ? now : shape),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, OutlinedBorder? shape)
        >.has('builder', builder),
      );
  }
}

// Material's ShapeBorderTween, without Material.
class _ShapeTween extends Tween<ShapeBorder?> {
  _ShapeTween({super.end});

  @override
  ShapeBorder? lerp(double t) => ShapeBorder.lerp(begin, end, t);
}

/// Resolves a component's styles for its states: the first style that sets a
/// value wins, and null means that none does. This is ui_core's [RawStyleOf].
///
/// ```dart
/// final look = ComicStyleOf([style, ComicTheme.of(context).components.chipStyle], states);
/// final fill = look.backgroundColor ?? colors.card;
/// ```
typedef ComicStyleOf = RawStyleOf;

/// The line around a component: the one of its style, or a line in [fallback]
/// with the theme's width.
///
/// ```dart
/// final look = ComicStyleOf([style, theme.components.cardStyle], const {});
/// final rim = comicBorderSide(theme, look, theme.colors.outline);
/// ```
BorderSide comicBorderSide(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback, [
  double own = 2.5,
]) => _comicBorderSide(theme, look, fallback, own, comicDisabledScreen);

/// The line around a filled button. When the button is disabled, it is as pale
/// as the button.
BorderSide comicFilledBorderSide(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback,
) => _comicBorderSide(theme, look, fallback, 2.5, comicDisabledFillScreen);

BorderSide _comicBorderSide(
  ComicThemeData theme,
  ComicStyleOf look,
  Color fallback,
  double own,
  double screen,
) {
  final side = look.side;
  final edge = look.sideColor;
  final error = look.states.contains(WidgetState.error);
  final disabled = look.states.contains(WidgetState.disabled);
  if ((side == null && edge == null) || (!error && !disabled)) {
    return side ??
        BorderSide(color: edge ?? fallback, width: theme.borderWidth(own));
  }
  final rest = look.at(
    look.states.difference(const {WidgetState.error, WidgetState.disabled}),
  );
  final explicit = side != null && side.color != rest.side?.color
      ? side.color
      : (edge != null && edge != rest.sideColor ? edge : null);
  final geometry = side ?? BorderSide(width: theme.borderWidth(own));
  final danger = theme.colors.tones.danger;
  if (disabled) {
    final plain = side?.color ?? edge!;
    // Keep the paper visible through the app's line, including on a custom fill.
    final faded = plain.withValues(alpha: plain.a * (1 - screen));
    return ComicAnsweredSide(geometry, explicit ?? (error ? danger : faded));
  }
  return geometry.copyWith(color: explicit ?? danger);
}

/// The line around a disabled row, in [color] or that of quiet text; null when
/// the style sets no line.
BorderSide? comicDisabledRowSide(
  ComicThemeData theme,
  ComicStyleOf look, {
  Color? color,
}) {
  if (!look.states.contains(WidgetState.disabled) ||
      (look.side == null && look.sideColor == null)) {
    return null;
  }
  return comicBorderSide(theme, look, color ?? theme.colors.textSecondary);
}

/// The extra space that keeps something rectangular away from a round corner of
/// [shape].
///
/// For a circle or a stadium, pass the shorter side of the content as
/// [shortestSide].
double comicCornerInset(
  OutlinedBorder? shape,
  TextDirection direction, {
  double? shortestSide,
}) {
  double radius = 0;
  if (shape is RoundedRectangleBorder) {
    final r = shape.borderRadius.resolve(direction);
    radius = [
      r.topLeft.x,
      r.topLeft.y,
      r.topRight.x,
      r.topRight.y,
      r.bottomLeft.x,
      r.bottomLeft.y,
      r.bottomRight.x,
      r.bottomRight.y,
    ].reduce(math.max);
    if (shortestSide != null) radius = math.min(radius, shortestSide / 2);
  } else if (shape is CircleBorder || shape is StadiumBorder) {
    radius = (shortestSide ?? 0) / 2;
  }
  return radius * (1 - math.sqrt(.5));
}
