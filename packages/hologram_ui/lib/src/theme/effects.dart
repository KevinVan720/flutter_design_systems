import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetStatePropertyAll;
import 'package:ui_core/ui_core.dart';

/// How much of the projection shows: Hologram's effects dial.
///
/// The identity is fixed: every surface is light of one hue rising from its
/// emitter, its own bottom edge, with bright edges over a faint fill, and words solid and
/// crisp above it. The dial turns down what decorates that light, knob by
/// knob, for an app that wants a quieter projection:
///
/// * [raster]: the scan raster's depth and the slow interference banding;
/// * [bloom]: the glow round edges, and how dense the planes are;
/// * [rise]: how strongly light rises from the emitter, and above 1 the
///   light pooled under cards, panels and overlays;
/// * [instability]: the error's jitter, and above 1 a faint ghost of each
///   edge, as a projector out of register shows, and a raster row that dims
///   for a moment on a press;
/// * [depth]: how far a dialog, free in the room, moves with the pointer
///   (parallax);
/// * [pitch]: how far apart the scan lines stand, in logical pixels;
/// * [fill]: how much of its plane a part shows at rest, down to its outline
///   alone;
/// * [outline]: how much of its outline stands between its corners, down to
///   four brackets, as a head-up display marks a thing.
///
/// Each knob but [pitch] is 1 in the [calm] preset, the package default.
/// [fullProjection]
/// turns everything up; [plain] keeps the identity alone. Nothing loops at
/// rest in any preset, and Reduce Motion stops every movement.
///
/// ```dart
/// HologramApp(effects: HologramEffects.plain, home: const Today())
/// ```
///
/// One part, or one kind of part on the theme, takes its own through its
/// style ([asStyle]):
///
/// ```dart
/// HologramCard(style: const HologramEffects(pitch: 6).asStyle(), child: const Text('Orbit'))
/// ```
///
/// {@category Theme}
@immutable
class HologramEffects with Diagnosticable {
  /// Every knob given; 1 is the calm projection's amount.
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

  /// The calm projection, the default: a fine still raster, light rising
  /// from a base emitter, a soft bloom, one jitter on an error.
  static const HologramEffects calm = HologramEffects();

  /// The full projection: a deep raster and strong banding, light pooled
  /// under every raised surface, split edges, a stronger bloom and deeper parallax.
  /// For a launcher, a showcase or a game's menus.
  static const HologramEffects fullProjection = HologramEffects(
    raster: 2,
    bloom: 1.75,
    rise: 1.5,
    instability: 2,
    depth: 1.5,
  );

  /// The identity alone: light edges on faint planes rising from their
  /// emitters, no raster, a trace of bloom, no jitter and no parallax.
  static const HologramEffects plain = HologramEffects(
    raster: 0,
    bloom: 0.4,
    rise: 0.6,
    instability: 0,
    depth: 0,
  );

  /// The scan raster's depth and the interference banding, times the calm
  /// amount.
  final double raster;

  /// The bloom round edges and the planes' density, times the calm amount.
  final double bloom;

  /// The rise of light from the emitter; above 1 light pools a little deeper
  /// under each raised surface's base.
  final double rise;

  /// The error's jitter; above 1 each edge gets a faint ghost a little above
  /// it, and a press dims one raster row for a moment.
  final double instability;

  /// How far a dialog moves with the pointer, times the calm 1 to 4 px.
  final double depth;

  /// How far one scan line stands from the next, in logical pixels: 3 is a
  /// fine raster, 6 a coarse one. It is drawn in whole device pixels, two at
  /// the least, so every line is as thick on every screen. A part out of use
  /// has its lines 3 further apart.
  final double pitch;

  /// How much of its plane a part shows at rest: 0 leaves the outline alone,
  /// 1 is the calm projection's faint pane. Dense light keeps its body at
  /// any value (the main action, a checked box, a switch that is on), and a
  /// hover, a press and a choice still light a part from within.
  final double fill;

  /// How much of a part's outline stands between its corners: 1 is a whole
  /// line round it, 0 leaves a bracket at each corner. Panels, menus, dialogs,
  /// buttons, fields and what is chosen in a bar have it; the main action, and
  /// small parts whose outline is their shape (a chip, a tick box, a switch),
  /// keep theirs whole. What floats over the page, a menu, a popover, a dialog,
  /// keeps a thin line between its brackets, where what is under it ends.
  /// Keyboard focus still burns the bottom edge.
  final double outline;

  /// Carries a part's own effects in its style ([asStyle]).
  static const RawStyleSlot<HologramEffects> slot =
      RawStyleSlot<HologramEffects>('hologram.effects', lerp: lerp);

  /// These effects as a part's style: on the part, or on the theme for every
  /// part of its kind, in place of the theme's own. [depth] is the app's and
  /// is not read from a part.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<HologramEffects>(this)});

  /// The banding's depth multiplier the [raster] knob gives.
  double get banding => raster <= 1 ? raster : 1 + (raster - 1) * 2.6;

  /// How deep the light pools under a raised surface, as the [rise] knob
  /// gives it (none up to 1).
  double get cone => rise <= 1 ? 0 : (rise - 1) * 3;

  /// How far above each edge its ghost lies, in logical pixels (none up to
  /// 1).
  double get fringe => instability <= 1 ? 0 : (instability - 1).clamp(0, 2);

  /// Whether a press dims one raster row for a moment.
  bool get dropsOnPress => instability > 1;

  /// How much denser planes are than the calm projection's.
  double get density => 1 + (bloom - 1) * 0.47;

  /// How much brighter edges are than the calm projection's.
  double get edgeGain => 1 + (bloom - 1) * 0.2;

  /// A copy with the knobs given changed.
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

  /// Between [a] and [b]; the [pitch] changes at the middle, so no lines
  /// crawl.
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

/// The effects a part's style layers give it.
///
/// {@category Theme}
extension HologramStyleOfEffects on RawStyleOf {
  /// The nearest layer's [HologramEffects], or null when none gives any.
  HologramEffects? get effects => slot(HologramEffects.slot);
}
