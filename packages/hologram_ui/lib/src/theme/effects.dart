import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetStatePropertyAll;
import 'package:ui_core/ui_core.dart';

/// How strong Hologram's effects are, for a quieter or a more playful app.
///
/// All but [pitch] are 1 by default, in [calm]; [fullProjection] turns them up
/// and [plain] down. The accent colour, bright borders and clear text stay in
/// all of them. No surface moves by itself, and Reduce Motion stops all
/// movement.
///
/// ```dart
/// HologramApp(effects: HologramEffects.plain, home: const Today())
/// ```
///
/// A single component, or one kind of component in the theme, gets its own
/// through its style, with [asStyle]:
///
/// ```dart
/// HologramCard(style: const HologramEffects(pitch: 6).asStyle(), child: const Text('Orbit'))
/// ```
///
/// {@category Theme}
@immutable
class HologramEffects with Diagnosticable {
  /// The effects, each given; 1 is the normal strength.
  const HologramEffects({
    this.raster = 1,
    this.bloom = 1,
    this.rise = 1,
    this.instability = 1,
    this.depth = 1,
    this.pitch = 3,
    this.fill = 1,
    this.outline = 1,
  }) : assert(raster >= 0),
       assert(bloom >= 0),
       assert(rise >= 0),
       assert(instability >= 0),
       assert(depth >= 0),
       assert(pitch > 0),
       assert(fill >= 0),
       assert(outline >= 0 && outline <= 1);

  /// The normal effects, the default.
  static const HologramEffects calm = HologramEffects();

  /// The strongest effects, for a launcher, a demo or the menus of a game.
  static const HologramEffects fullProjection = HologramEffects(
    raster: 2,
    bloom: 1.75,
    rise: 1.5,
    instability: 2,
    depth: 1.5,
  );

  /// The quietest effects: no scan lines, no shake, no movement with the mouse,
  /// and only a little glow.
  static const HologramEffects plain = HologramEffects(
    raster: 0,
    bloom: 0.4,
    rise: 0.6,
    instability: 0,
    depth: 0,
  );

  /// How strong the scan lines and the wide bands are.
  final double raster;

  /// How strong the glow round borders is, and how bright surfaces are.
  final double bloom;

  /// How much brighter surfaces get at the bottom; above 1 there is also light
  /// below cards, menus and dialogs.
  final double rise;

  /// How strongly an error shakes; above 1 each edge has a faint copy a little
  /// above it, and a press dims one line for a moment.
  final double instability;

  /// How far a dialog moves with the mouse; 1 is up to 4 pixels.
  final double depth;

  /// The distance between the scan lines, in logical pixels: 3 is fine and 6
  /// coarse. It is rounded to whole device pixels, two or more, so that all
  /// lines are equally thick. Disabled components have them 3 further apart.
  final double pitch;

  /// How much of a surface is filled: 0 leaves only the border. The main
  /// button, a ticked checkbox and a switch that is on stay filled, and
  /// hovered, pressed and selected things still light up.
  final double fill;

  /// How much of the border is drawn between the corners, 0 to 1: with 0 only a
  /// bracket at each corner is left.
  ///
  /// It applies to panels, menus, dialogs, buttons, fields and selected items.
  /// The main button, chips, checkboxes and switches keep their whole border,
  /// and menus, popovers and dialogs keep a thin line between the brackets. The
  /// keyboard focus still lights the bottom edge.
  final double outline;

  /// The slot in a style that holds a component's own effects ([asStyle]).
  static const RawStyleSlot<HologramEffects> slot =
      RawStyleSlot<HologramEffects>('hologram.effects', lerp: lerp);

  /// These effects as a style, for one component, or in the theme for all of a
  /// kind. They replace the theme's; [depth] is only read from the theme.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<HologramEffects>(this)});

  /// How strong the wide bands are, from [raster].
  double get banding => raster <= 1 ? raster : 1 + (raster - 1) * 2.6;

  /// How deep the light below a surface is, from [rise]; 0 up to 1.
  double get cone => rise <= 1 ? 0 : (rise - 1) * 3;

  /// The distance between an edge and its faint copy, from [instability], in
  /// logical pixels; 0 up to 1.
  double get fringe => instability <= 1 ? 0 : (instability - 1).clamp(0, 2);

  /// Whether a press dims one line for a moment.
  bool get dropsOnPress => instability > 1;

  /// How bright surfaces are, from [bloom]; 1 is normal.
  double get density => 1 + (bloom - 1) * 0.47;

  /// How bright borders are, from [bloom]; 1 is normal.
  double get edgeGain => 1 + (bloom - 1) * 0.2;

  /// A copy with the given values replaced.
  HologramEffects copyWith({
    double? raster,
    double? bloom,
    double? rise,
    double? instability,
    double? depth,
    double? pitch,
    double? fill,
    double? outline,
  }) => HologramEffects(
    raster: raster ?? this.raster,
    bloom: bloom ?? this.bloom,
    rise: rise ?? this.rise,
    instability: instability ?? this.instability,
    depth: depth ?? this.depth,
    pitch: pitch ?? this.pitch,
    fill: fill ?? this.fill,
    outline: outline ?? this.outline,
  );

  /// Effects between [a] and [b]. [pitch] changes in the middle, so that no
  /// lines crawl.
  static HologramEffects lerp(HologramEffects a, HologramEffects b, double t) {
    double l(double x, double y) => lerpDouble(x, y, t)!;
    return HologramEffects(
      raster: l(a.raster, b.raster),
      bloom: l(a.bloom, b.bloom),
      rise: l(a.rise, b.rise),
      instability: l(a.instability, b.instability),
      depth: l(a.depth, b.depth),
      pitch: t < 0.5 ? a.pitch : b.pitch,
      fill: l(a.fill, b.fill),
      outline: l(a.outline, b.outline),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramEffects &&
      other.raster == raster &&
      other.bloom == bloom &&
      other.rise == rise &&
      other.instability == instability &&
      other.depth == depth &&
      other.pitch == pitch &&
      other.fill == fill &&
      other.outline == outline;

  @override
  int get hashCode => Object.hash(
    raster,
    bloom,
    rise,
    instability,
    depth,
    pitch,
    fill,
    outline,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('raster', raster, defaultValue: 1))
      ..add(DoubleProperty('bloom', bloom, defaultValue: 1))
      ..add(DoubleProperty('rise', rise, defaultValue: 1))
      ..add(DoubleProperty('instability', instability, defaultValue: 1))
      ..add(DoubleProperty('depth', depth, defaultValue: 1))
      ..add(DoubleProperty('pitch', pitch, defaultValue: 3))
      ..add(DoubleProperty('fill', fill, defaultValue: 1))
      ..add(DoubleProperty('outline', outline, defaultValue: 1));
  }
}

/// Reads the effects from the styles of a component.
///
/// {@category Theme}
extension HologramStyleOfEffects on RawStyleOf {
  /// The [HologramEffects] of the first style that has some, or null.
  HologramEffects? get effects => slot(HologramEffects.slot);
}
