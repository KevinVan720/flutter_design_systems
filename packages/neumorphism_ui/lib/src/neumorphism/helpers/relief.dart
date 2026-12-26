// The relief a surface casts at a moment: the theme's relief (`NeumorphicThemeData.relief`) and a part's own over it
// (its style's `NeumorphicReliefStyle.slot`, `depth` and `shadows`), and how much of its shadows show while a part
// rises, sinks or fades. Parts pass it to the painters; no page reads it.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../component_themes.dart';
import '../theme.dart';

/// How far a surface's light and shadow stand off it ([depth], 1 as the look was designed), how much of them shows
/// ([strength]: 1 as designed, 0 none, more stronger; a part rising, sinking or fading moves it), how wide they blur
/// ([blur], a multiple of the look's own), the form of its surface ([form]; null: the part's own), and an app's own
/// shadows in their place ([shadows]), and how far a focused part rises ([focusLift]).
@immutable
class NeumorphicReliefDepth {
  /// A relief of [depth], [strength] of its shadows showing.
  const NeumorphicReliefDepth({
    this.depth = 1,
    this.strength = 1,
    this.blur = 1,
    this.form,
    this.shadows,
    this.focusLift = 1,
    this.outline = 0,
  });

  /// Offset multiplier.
  final double depth;

  /// Opacity multiplier; never changes the surface or its printed boundary.
  final double strength;

  /// Blur multiplier, over [depth]'s.
  final double blur;

  /// The surface's form; null: the part's own.
  final NeumorphicForm? form;

  /// Shadows drawn as given in place of the relief's pair: round a raised surface, inside a pressed one.
  final List<BoxShadow>? shadows;

  /// How far a part rises for keyboard focus, a multiple of the look's own lift and its least throw; 0 none.
  final double focusLift;

  /// How much of the fine outline shows that stands in for a relief turned low ([outlineFor]), 0 to 1. It is the
  /// theme's and the style's, so a part that rises, sinks or fades keeps it.
  final double outline;

  /// The outline for a relief of [depth] and [strength]: none while a fifth of the look's own relief is left, all of it
  /// with none. Below a fifth the light and the shadow no longer show where a part ends.
  static double outlineFor(double depth, double strength) =>
      (1 - depth * strength / .2).clamp(0.0, 1.0);

  /// [face], a colour of a wall's own slope of light, as it stands under this relief: flat on the page
  /// ([NeumorphicColors.background]) once the outline has taken the relief's place.
  Color wall(Color face, NeumorphicColors c) =>
      outline == 0 ? face : Color.lerp(face, c.background, outline)!;

  /// A copy replacing the supplied values.
  NeumorphicReliefDepth copyWith({
    double? depth,
    double? strength,
    double? blur,
    double? focusLift,
    double? outline,
  }) => NeumorphicReliefDepth(
    depth: depth ?? this.depth,
    strength: strength ?? this.strength,
    blur: blur ?? this.blur,
    form: form,
    shadows: shadows,
    focusLift: focusLift ?? this.focusLift,
    outline: outline ?? this.outline,
  );

  /// Blends the multipliers; the form and the shadows change at the middle.
  static NeumorphicReliefDepth lerp(
    NeumorphicReliefDepth a,
    NeumorphicReliefDepth b,
    double t,
  ) => a == b
      ? a
      : NeumorphicReliefDepth(
          depth: lerpDouble(a.depth, b.depth, t)!,
          strength: lerpDouble(a.strength, b.strength, t)!,
          blur: lerpDouble(a.blur, b.blur, t)!,
          form: t < .5 ? a.form : b.form,
          shadows: BoxShadow.lerpList(a.shadows, b.shadows, t),
          focusLift: lerpDouble(a.focusLift, b.focusLift, t)!,
          outline: lerpDouble(a.outline, b.outline, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicReliefDepth &&
      other.depth == depth &&
      other.strength == strength &&
      other.blur == blur &&
      other.form == form &&
      other.focusLift == focusLift &&
      other.outline == outline &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    depth,
    strength,
    blur,
    form,
    shadows == null ? null : Object.hashAll(shadows!),
    focusLift,
    outline,
  );
}

/// The relief a theme casts: its [NeumorphicThemeData.relief].
extension NeumorphicThemeRelief on NeumorphicThemeData {
  /// The theme's relief: [NeumorphicReliefStyle.distance] (the shape scheme's depth when null), intensity, blur and
  /// form of [NeumorphicThemeData.relief].
  NeumorphicReliefDepth get reliefDepth => NeumorphicReliefDepth(
    depth: relief.distance ?? shapeScheme.depth ?? 1,
    strength: relief.intensity ?? 1,
    blur: relief.blur ?? 1,
    form: relief.form,
    focusLift: relief.focusLift ?? 1,
    outline: NeumorphicReliefDepth.outlineFor(
      relief.distance ?? shapeScheme.depth ?? 1,
      relief.intensity ?? 1,
    ),
  );

  /// How much relief a chart's grooves and marks keep, 1 at the look's own: they are too small to stand further out, so
  /// a deeper relief shows in them by its [NeumorphicReliefStyle.intensity] alone, and too thin to fade as a face does,
  /// so under a low relief they keep the root of what is left of it.
  double get chartRelief =>
      math.sqrt(reliefDepth.strength * math.min(1, reliefDepth.depth));
}

/// The relief a part draws under [theme] from its style layers [look]: the theme's relief with the layers' own over it
/// ([NeumorphicReliefStyle.slot]), its distance times the layers' `depth`, and the layers' `shadows` in place of the
/// relief's pair.
///
/// An object of several pieces (a dial, the wall) passes [ofPieces]: a style's `shadows` are for one surface, and are not
/// drawn round each piece.
NeumorphicReliefDepth neumorphicElevation(
  NeumorphicThemeData theme,
  RawStyleOf look, {
  bool ofPieces = false,
}) {
  final shadows = ofPieces ? null : look.shadows;
  final relief = theme.relief.merge(look.relief);
  final depth =
      (relief.distance ?? theme.shapeScheme.depth ?? 1) * (look.depth ?? 1);
  final strength = relief.intensity ?? 1;
  return NeumorphicReliefDepth(
    depth: depth,
    strength: strength,
    blur: relief.blur ?? 1,
    form: relief.form,
    shadows: shadows,
    focusLift: relief.focusLift ?? 1,
    // An app's own shadows stand in for the relief as given.
    outline: shadows == null
        ? NeumorphicReliefDepth.outlineFor(depth, strength)
        : 0,
  );
}
