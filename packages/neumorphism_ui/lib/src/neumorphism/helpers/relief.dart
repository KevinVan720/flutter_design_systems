// The relief a surface casts at a moment: the theme's relief (`NeumorphicThemeData.relief`) and a part's own over it
// (its style's `NeumorphicReliefStyle.slot`, `depth` and `shadows`), and how much of its shadows show while a part
// rises, sinks or fades. Parts pass it to the painters; no page reads it.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../component_themes.dart';
import '../theme.dart';

/// The relief of a surface with all its values: how far, how strong and how soft its shadows are.
@immutable
class NeumorphicReliefDepth {
  /// A relief with [depth] and [strength].
  const NeumorphicReliefDepth({
    this.depth = 1,
    this.strength = 1,
    this.blur = 1,
    this.form,
    this.shadows,
    this.focusLift = 1,
    this.outline = 0,
  });

  /// How far the shadows reach; 1 is the default.
  final double depth;

  /// How strong the shadows are; 0 shows none, and 1 is the default.
  final double strength;

  /// How soft the shadows are; 1 is the default.
  final double blur;

  /// The form of the surface; null uses that of the component.
  final NeumorphicForm? form;

  /// Shadows of your own in place of the relief; for a pressed surface they are inside it.
  final List<BoxShadow>? shadows;

  /// How far a component is raised for the keyboard focus; 1 is the default, and 0 is not at all.
  final double focusLift;

  /// How much of a thin outline shows, from 0 to 1. It replaces a relief that is too weak to see.
  final double outline;

  /// The [outline] for a relief of [depth] and [strength]: 0 unless less than a fifth of the default relief is left,
  /// and 1 for no relief.
  static double outlineFor(double depth, double strength) =>
      (1 - depth * strength / .2).clamp(0.0, 1.0);

  /// The colour [face] of a raised surface under this relief. The more of the [outline] shows, the closer it is to
  /// [NeumorphicColors.background].
  Color wall(Color face, NeumorphicColors c) =>
      outline == 0 ? face : Color.lerp(face, c.background, outline)!;

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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

/// The relief of a theme.
extension NeumorphicThemeRelief on NeumorphicThemeData {
  /// The relief of this theme, with every value from [NeumorphicThemeData.relief] or its default.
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

  /// How much relief the marks of a chart keep, where 1 is the default. It depends only on how strong the relief is,
  /// not on how far it reaches.
  double get chartRelief =>
      math.sqrt(reliefDepth.strength * math.min(1, reliefDepth.depth));
}

/// The relief of a component: that of [theme] with the changes in [look], and its shadows in place of it. Set
/// [ofPieces] for a component with several surfaces, such as a dial, which doesn't use the shadows.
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
