import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The settings of the light: how bright it is, how far it reaches and how it
/// moves.
///
/// Give them to the app, such as `AuroraThemeData.dark(effects:
/// AuroraEffects.quiet)`, to a component in the theme, or to one `style`. A
/// value of null comes from the level above, and at last from [full]. With a
/// [light] of 0 there is no light, as with the system setting for more
/// contrast.
///
/// ```dart
/// AuroraButton.primary(
///   style: const AuroraEffects(light: 0.5).asStyle(),
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AuroraEffects with Diagnosticable {
  /// Settings of your own. Null takes the value from the level above.
  const AuroraEffects({
    this.light,
    this.reach,
    this.rise,
    this.falloff,
    this.drift,
    this.curtain,
  }) : assert(light == null || light >= 0),
       assert(reach == null || reach >= 0),
       assert(rise == null || rise >= 0),
       assert(falloff == null || falloff > 0),
       assert(drift == null || drift >= 0),
       assert(curtain == null || curtain >= 0);

  /// All light. This is the default.
  static const AuroraEffects full = AuroraEffects(
    light: 1,
    reach: 1,
    rise: 1,
    falloff: 2,
    drift: 1,
    curtain: 1,
  );

  /// Half as much light, lower, slower and without curtains, for a page people
  /// use for hours.
  static const AuroraEffects quiet = AuroraEffects(
    light: 0.5,
    reach: 0.7,
    rise: 0.7,
    drift: 0.5,
    curtain: 0,
  );

  /// Only the bright line at the edge, for a page with many small components.
  static const AuroraEffects line = AuroraEffects(
    reach: 0,
    rise: 0,
    curtain: 0,
  );

  /// No light, only greys.
  static const AuroraEffects plain = AuroraEffects(light: 0);

  /// The key for these settings in the [RawStyle.slots] of a style.
  static const RawStyleSlot<AuroraEffects> slot = RawStyleSlot<AuroraEffects>(
    'aurora.effects',
    lerp: lerp,
  );

  /// How bright the light is: 1 by default, 0 for none.
  final double? light;

  /// How far the light of a hovered or working component reaches in from the
  /// edge: 1 is up to 28 pixels, 0 only the edge.
  final double? reach;

  /// How high the light rises from the edge, as a factor: 1 by default, 0 for
  /// only the bright line.
  final double? rise;

  /// How fast the light gets weaker away from the edge: 2 by default, 1 for a
  /// wide soft light, 4 for a narrow one.
  final double? falloff;

  /// How fast the colours of something that is running move; 0 for not at all.
  final double? drift;

  /// How high the curtain of light on a running [AuroraCard] is, as a
  /// factor: 1 by default, 0 for none.
  final double? curtain;

  /// A style with these settings.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<AuroraEffects>(this)});

  /// A copy with the values that [other] has.
  AuroraEffects merge(AuroraEffects? other) => other == null
      ? this
      : AuroraEffects(
          light: other.light ?? light,
          reach: other.reach ?? reach,
          rise: other.rise ?? rise,
          falloff: other.falloff ?? falloff,
          drift: other.drift ?? drift,
          curtain: other.curtain ?? curtain,
        );

  /// A copy with the given values replaced.
  AuroraEffects copyWith({
    double? light,
    double? reach,
    double? rise,
    double? falloff,
    double? drift,
    double? curtain,
  }) => AuroraEffects(
    light: light ?? this.light,
    reach: reach ?? this.reach,
    rise: rise ?? this.rise,
    falloff: falloff ?? this.falloff,
    drift: drift ?? this.drift,
    curtain: curtain ?? this.curtain,
  );

  /// Between [a] and [b] at [t].
  static AuroraEffects lerp(AuroraEffects a, AuroraEffects b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    return AuroraEffects(
      light: l(a.light, b.light),
      reach: l(a.reach, b.reach),
      rise: l(a.rise, b.rise),
      falloff: l(a.falloff, b.falloff),
      drift: l(a.drift, b.drift),
      curtain: l(a.curtain, b.curtain),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuroraEffects &&
      other.light == light &&
      other.reach == reach &&
      other.rise == rise &&
      other.falloff == falloff &&
      other.drift == drift &&
      other.curtain == curtain;

  @override
  int get hashCode => Object.hash(light, reach, rise, falloff, drift, curtain);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('light', light, defaultValue: null))
      ..add(DoubleProperty('reach', reach, defaultValue: null))
      ..add(DoubleProperty('rise', rise, defaultValue: null))
      ..add(DoubleProperty('falloff', falloff, defaultValue: null))
      ..add(DoubleProperty('drift', drift, defaultValue: null))
      ..add(DoubleProperty('curtain', curtain, defaultValue: null));
  }
}

/// The settings for a component with [style]: its own over the theme's over
/// [AuroraEffects.full], and no light with more contrast. [own] comes first.
AuroraEffects auroraEffectsOf(
  BuildContext context, {
  RawStyleOf? style,
  AuroraEffects? own,
}) {
  var out = AuroraEffects.full.merge(AuroraTheme.of(context).effects);
  if (style != null) {
    for (final layer in style.layers.reversed) {
      final given = layer?.slots[AuroraEffects.slot]?.resolve(style.states);
      if (given is AuroraEffects) out = out.merge(given);
    }
  }
  out = out.merge(own);
  final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
  return contrast ? out.copyWith(light: 0) : out;
}
