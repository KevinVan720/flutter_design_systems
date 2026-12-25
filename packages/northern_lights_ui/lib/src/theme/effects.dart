import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The levers of the light: how much of it there is, how deep and how high
/// its colours go, how they fall off, how they drift, and the
/// curtain over what runs.
///
/// The same object goes in three places, and the nearest one wins, value by
/// value:
///
/// 1. the app: `AuroraThemeData.dark(effects: AuroraEffects.quiet)`;
/// 2. one kind of part: that part's style on the theme;
/// 3. one part: its own `style:`.
///
/// ```dart
/// AuroraButton.primary(
///   style: const AuroraEffects(light: 0.5).asStyle(),
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
///
/// A value left null is the next place's, and in the end [full]'s. [quiet],
/// [line] and [plain] are sets of values; an app writes its own the same way.
///
/// With [light] at 0 there is no colour, and the program that draws light is
/// never asked: what is chosen or on has a brighter face, the main action a
/// solid one, what is in use a white line, and what is wrong keeps its red:
/// a colour that says something is not the light. Those forms are also
/// what someone who asks the system for more contrast gets, whatever is set
/// here.
///
/// {@category Theme}
@immutable
class AuroraEffects with Diagnosticable {
  /// The values given; one left null is the next place's.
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

  /// The light as it was designed.
  static const AuroraEffects full = AuroraEffects(
    light: 1,
    reach: 1,
    rise: 1,
    falloff: 2,
    drift: 1,
    curtain: 1,
  );

  /// Half of it: lower, slower and without the curtain. For a page people read
  /// or work in for hours.
  static const AuroraEffects quiet = AuroraEffects(
    light: 0.5,
    reach: 0.7,
    rise: 0.7,
    drift: 0.5,
    curtain: 0,
  );

  /// Only the bright line on the edge, with next to no colour behind the
  /// words. For dense pages and small parts.
  static const AuroraEffects line = AuroraEffects(
    reach: 0,
    rise: 0,
    curtain: 0,
  );

  /// No light: neutral greys, and every state in its form without it.
  static const AuroraEffects plain = AuroraEffects(light: 0);

  /// The key a part's style gives its own effects under ([RawStyle.slots]).
  static const RawStyleSlot<AuroraEffects> slot = RawStyleSlot<AuroraEffects>(
    'aurora.effects',
    lerp: lerp,
  );

  /// How bright the light is: 1 as the look was designed, 0 none.
  final double? light;

  /// How far colour reaches in from an edge that opens, under a pointer or
  /// round a busy part: 1 is up to 28 logical pixels, 0 only the edge itself.
  final double? reach;

  /// How high the colours of a lit part rise from its lower edge, as a
  /// multiple of the look's own; 0 leaves the bright line.
  final double? rise;

  /// How colour falls off with its depth, as a power of what is left of it: 2
  /// as the look was designed, 1 a wide soft haze, 4 a thin glow close to the
  /// edge.
  final double? falloff;

  /// How fast the colours of a running part move; 0 holds them still, and no
  /// frame is drawn for them.
  final double? drift;

  /// How high the curtain of light over a running panel hangs, as a multiple of
  /// the look's own; 0 leaves it out, and the colours rise from the edge.
  final double? curtain;

  /// This as a part's style: [slot] set to this in every state.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<AuroraEffects>(this)});

  /// This with [other]'s values over it where [other] gives them.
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

  /// This with the values given changed.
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

  /// Between [a] and [b].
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

/// The light of a part whose style is [style], every value set: its layers'
/// own over the theme's over [AuroraEffects.full], and none under Increase
/// Contrast. [own] is nearer than all of them. Not exported.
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
