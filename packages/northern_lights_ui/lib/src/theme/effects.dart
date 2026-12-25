import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How much of the light shows, on the whole app, on one kind of part or on
/// one part.
///
/// The same object goes in three places, and the nearest one wins, value by
/// value:
///
/// 1. the app: `AuroraThemeData.dark(effects: AuroraEffects.quiet)`;
/// 2. one kind of part: that part's style on the theme,
///    `buttonStyle: AuroraEffects.plain.asStyle()`;
/// 3. one part: its own `style:`,
///    `AuroraButton(style: AuroraEffects.plain.asStyle(), ...)`.
///
/// A value left null is the next place's. At [plain] there is no colour and
/// the program that draws light is never asked: what is chosen or on has a
/// brighter face, the main action a solid one, and what is wrong or in use a
/// white line. Those forms are also what a reader who asks the system for
/// more contrast gets.
///
/// ```dart
/// AuroraButton.main(
///   style: const AuroraEffects(light: 0.5).asStyle(),
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AuroraEffects with Diagnosticable {
  /// The values given; one left null is the next place's.
  const AuroraEffects({this.light, this.rise, this.drift, this.arc})
    : assert(light == null || light >= 0),
      assert(rise == null || rise >= 0),
      assert(drift == null || drift >= 0),
      assert(arc == null || arc >= 0);

  /// All of the light, the package's own.
  static const AuroraEffects full = AuroraEffects(
    light: 1,
    rise: 1,
    drift: 1,
    arc: 1,
  );

  /// Half of it: lower, slower and without the pale arc.
  static const AuroraEffects quiet = AuroraEffects(
    light: 0.5,
    rise: 0.7,
    drift: 0.5,
    arc: 0,
  );

  /// None: neutral greys, and every state in its form without light.
  static const AuroraEffects plain = AuroraEffects(
    light: 0,
    rise: 0,
    drift: 0,
    arc: 0,
  );

  /// The key a part's style gives its own effects under ([RawStyle.slots]).
  static const RawStyleSlot<AuroraEffects> slot = RawStyleSlot<AuroraEffects>(
    'aurora.effects',
    lerp: lerp,
  );

  /// How bright the light is: 1 as the look was designed, 0 none.
  final double? light;

  /// How far the colours rise from an edge, as a multiple of the look's own.
  final double? rise;

  /// How fast the colours of a running part move; 0 holds them still, and no
  /// frame is drawn for them.
  final double? drift;

  /// How high the pale arc of a running panel stands, as a multiple of the
  /// look's own; 0 leaves it out.
  final double? arc;

  /// This as a part's style: [slot] set to this in every state.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<AuroraEffects>(this)});

  /// This with [other]'s values over it where [other] gives them.
  AuroraEffects merge(AuroraEffects? other) => other == null
      ? this
      : AuroraEffects(
          light: other.light ?? light,
          rise: other.rise ?? rise,
          drift: other.drift ?? drift,
          arc: other.arc ?? arc,
        );

  /// This with the values given changed.
  AuroraEffects copyWith({
    double? light,
    double? rise,
    double? drift,
    double? arc,
  }) => AuroraEffects(
    light: light ?? this.light,
    rise: rise ?? this.rise,
    drift: drift ?? this.drift,
    arc: arc ?? this.arc,
  );

  /// Between [a] and [b].
  static AuroraEffects lerp(AuroraEffects a, AuroraEffects b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    return AuroraEffects(
      light: l(a.light, b.light),
      rise: l(a.rise, b.rise),
      drift: l(a.drift, b.drift),
      arc: l(a.arc, b.arc),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuroraEffects &&
      other.light == light &&
      other.rise == rise &&
      other.drift == drift &&
      other.arc == arc;

  @override
  int get hashCode => Object.hash(light, rise, drift, arc);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('light', light, defaultValue: null))
      ..add(DoubleProperty('rise', rise, defaultValue: null))
      ..add(DoubleProperty('drift', drift, defaultValue: null))
      ..add(DoubleProperty('arc', arc, defaultValue: null));
  }
}

/// A part's effects from its style layers.
///
/// {@category Theme}
extension AuroraStyleOfEffects on RawStyleOf {
  /// The layers' [AuroraEffects.slot]s at the part's states over [theme]'s,
  /// the nearest first, value by value.
  AuroraEffects effectsOver(AuroraEffects theme) {
    var out = AuroraEffects.full.merge(theme);
    for (final layer in layers.reversed) {
      final given = layer?.slots[AuroraEffects.slot]?.resolve(states);
      if (given is AuroraEffects) out = out.merge(given);
    }
    return out;
  }
}
