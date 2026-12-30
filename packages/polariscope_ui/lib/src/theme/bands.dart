import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetStatePropertyAll;
import 'package:ui_core/ui_core.dart';

import 'style.dart';

/// The bands of colour in the plastic while nobody touches it.
///
/// They are part of the theme's effects. One component, or all of a kind, gets
/// its own with [asStyle]:
///
/// ```dart
/// PolariscopeThemeData.light(
///   effects: PolariscopeEffects.standard.copyWith(
///     bands: const PolariscopeBands(strength: 0.5, cover: 0.4),
///   ),
/// )
/// PolariscopeButton(style: PolariscopeBands.rich.asStyle(), onPressed: start, child: const Text('Start'))
/// ```
///
/// Text stays easy to read, however strong they are.
///
/// {@category Theme}
@immutable
class PolariscopeBands with Diagnosticable {
  /// Bands with the given values; the defaults are Polariscope's own.
  const PolariscopeBands({
    this.strength = 0.55,
    this.cover = 0.6,
    this.width = 1,
    this.colors = 1,
    this.shift = 1,
    this.drift = 0,
  }) : assert(strength >= 0),
       assert(cover >= 0),
       assert(width >= 0),
       assert(colors >= 0),
       assert(shift >= 0),
       assert(drift >= 0);

  /// No bands: the plastic is clear until it is touched.
  static const PolariscopeBands none = PolariscopeBands(strength: 0);

  /// Fainter bands, for what is read closely, such as a table or a form.
  static const PolariscopeBands calm = PolariscopeBands(
    strength: 0.4,
    cover: 0.3,
    width: 1.2,
    colors: 0.8,
    shift: 0.6,
  );

  /// Strong bands everywhere, for a component that should stand out.
  static const PolariscopeBands rich = PolariscopeBands(
    strength: 1,
    cover: 1,
    width: 0.9,
    colors: 1.3,
    shift: 1.4,
  );

  /// How strong the colours are, from 0 for none to 1 for the strongest on
  /// which text is easy to read.
  final double strength;

  /// How much of a component the bands cover: 0 is a narrow edge, 1 all of it.
  final double cover;

  /// How wide the bands are; 1 is Polariscope's own width.
  final double width;

  /// How many colours follow each other in the bands; 1 is Polariscope's own
  /// number.
  final double colors;

  /// How far the bands move with the pointer, with scrolling and when a window
  /// opens; 1 is Polariscope's own. With Reduce Motion on they stay still.
  final double shift;

  /// How fast the bands move by themselves: 0 is still, and 1 takes about half
  /// a minute from one side to the other.
  ///
  /// Charts, tables, fields and long lists stay still, and so does everything
  /// with Reduce Motion on. Of the presets only [PolariscopeEffects.vivid] has
  /// it. A widget test's `pumpAndSettle` still settles.
  final double drift;

  /// The place of the bands in a style. [asStyle] fills it.
  static const RawStyleSlot<PolariscopeBands> slot =
      RawStyleSlot<PolariscopeBands>('polariscope.bands', lerp: lerp);

  /// These bands as a style. A component that has it doesn't continue the bands
  /// of what it is on.
  PolariscopeStyle asStyle() => PolariscopeStyle(
    slots: {slot: WidgetStatePropertyAll<PolariscopeBands>(this)},
  );

  /// A copy with the given values replaced.
  PolariscopeBands copyWith({
    double? strength,
    double? cover,
    double? width,
    double? colors,
    double? shift,
    double? drift,
  }) => PolariscopeBands(
    strength: strength ?? this.strength,
    cover: cover ?? this.cover,
    width: width ?? this.width,
    colors: colors ?? this.colors,
    shift: shift ?? this.shift,
    drift: drift ?? this.drift,
  );

  /// The bands at [t] between [a] and [b].
  static PolariscopeBands lerp(
    PolariscopeBands a,
    PolariscopeBands b,
    double t,
  ) => PolariscopeBands(
    strength: lerpDouble(a.strength, b.strength, t)!,
    cover: lerpDouble(a.cover, b.cover, t)!,
    width: lerpDouble(a.width, b.width, t)!,
    colors: lerpDouble(a.colors, b.colors, t)!,
    shift: lerpDouble(a.shift, b.shift, t)!,
    drift: lerpDouble(a.drift, b.drift, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeBands &&
      other.strength == strength &&
      other.cover == cover &&
      other.width == width &&
      other.colors == colors &&
      other.shift == shift &&
      other.drift == drift;

  @override
  int get hashCode => Object.hash(strength, cover, width, colors, shift, drift);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('strength', strength))
      ..add(DoubleProperty('cover', cover))
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('colors', colors))
      ..add(DoubleProperty('shift', shift))
      ..add(DoubleProperty('drift', drift));
  }
}
