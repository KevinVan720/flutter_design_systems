/// Sketch's effects: how much its lines wobble, and its other decoration.
library;

import 'package:flutter/foundation.dart';

import 'hatch.dart';

export 'hatch.dart' show SketchHatch, SketchHatchPattern;

/// How a stronger outline is drawn, such as round a chosen option, an error or
/// a field with the keyboard focus.
///
/// {@category Theme}
enum SketchSecondPass {
  /// With a second line, a little outside the first. The default.
  apart,

  /// With a second line, close to the first.
  close,

  /// Without a second line, but thicker.
  off,
}

/// How strongly Sketch looks drawn by hand: how much its lines wobble, how it
/// fills surfaces with lines, and some of its movements.
///
/// There are three presets, [full], [quiet] and [plain], and each value can be
/// set by itself, such as `SketchEffects.quiet.copyWith(hatch:
/// SketchHatch.dense)`.
///
/// ```dart
/// SketchThemeData.light().copyWith(effects: SketchEffects.quiet)
/// ```
///
/// {@category Theme}
@immutable
class SketchEffects with Diagnosticable {
  /// Effects with the given values; the defaults are those of [full].
  const SketchEffects({
    this.wobble = 1,
    this.bowing = 0,
    this.overshoot = 1,
    this.secondPass = SketchSecondPass.apart,
    this.hatch = SketchHatch.dense,
    this.drawOn = true,
    this.pageTravel = true,
    this.tilt = true,
  });

  /// All effects. The default.
  static const SketchEffects full = SketchEffects();

  /// Fewer effects: the lines wobble less, surfaces are filled with fewer
  /// lines, and pages, dialogs and check marks move less.
  static const SketchEffects quiet = SketchEffects(
    wobble: 0.6,
    overshoot: 0.3,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.sparse,
    drawOn: false,
    pageTravel: false,
    tilt: false,
  );

  /// No effects: straight lines, exact circles and icons, and plain colours
  /// instead of lines that fill a surface.
  static const SketchEffects plain = SketchEffects(
    wobble: 0,
    overshoot: 0,
    secondPass: SketchSecondPass.off,
    hatch: SketchHatch.flat,
    drawOn: false,
    pageTravel: false,
    tilt: false,
  );

  /// The presets by name: full, quiet and plain.
  static const Map<String, SketchEffects> presets = {
    'full': full,
    'quiet': quiet,
    'plain': plain,
  };

  /// How much the lines, circles and icons wobble: 0 is not at all, 1 is the
  /// default, and 2 is twice as much.
  final double wobble;

  /// How much a line curves along its length: 0, the default, is not at all,
  /// and 1 is about a hundredth of its length.
  final double bowing;

  /// How far a line runs past a corner: 0 is not at all, 1 is the default, and
  /// 2 is twice as far.
  final double overshoot;

  /// How a stronger outline is drawn.
  final SketchSecondPass secondPass;

  /// The lines that fill a surface.
  final SketchHatch hatch;

  /// Whether check marks and the line for the keyboard focus are drawn from
  /// their start. If false, they appear at once, as they do with Reduce Motion.
  final bool drawOn;

  /// Whether a new page moves up as it opens. If false, it only fades in.
  final bool pageTravel;

  /// Whether a dialog turns a little as it opens.
  final bool tilt;

  /// The same as [wobble].
  double get line => wobble;

  /// The same as [overshoot].
  double get past => overshoot;

  /// The name of the preset with these values; null if there is none.
  String? get presetName {
    for (final MapEntry(:key, :value) in presets.entries) {
      if (value == this) return key;
    }
    return null;
  }

  /// A copy with the given values replaced.
  SketchEffects copyWith({
    double? wobble,
    double? bowing,
    double? overshoot,
    SketchSecondPass? secondPass,
    SketchHatch? hatch,
    bool? drawOn,
    bool? pageTravel,
    bool? tilt,
  }) => SketchEffects(
    wobble: wobble ?? this.wobble,
    bowing: bowing ?? this.bowing,
    overshoot: overshoot ?? this.overshoot,
    secondPass: secondPass ?? this.secondPass,
    hatch: hatch ?? this.hatch,
    drawOn: drawOn ?? this.drawOn,
    pageTravel: pageTravel ?? this.pageTravel,
    tilt: tilt ?? this.tilt,
  );

  /// The effects at [t] between [a] and [b].
  static SketchEffects lerp(SketchEffects a, SketchEffects b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final near = t < 0.5 ? a : b;
    return near.copyWith(
      wobble: a.wobble + (b.wobble - a.wobble) * t,
      bowing: a.bowing + (b.bowing - a.bowing) * t,
      overshoot: a.overshoot + (b.overshoot - a.overshoot) * t,
      hatch: SketchHatch.lerp(a.hatch, b.hatch, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SketchEffects &&
      other.wobble == wobble &&
      other.bowing == bowing &&
      other.overshoot == overshoot &&
      other.secondPass == secondPass &&
      other.hatch == hatch &&
      other.drawOn == drawOn &&
      other.pageTravel == pageTravel &&
      other.tilt == tilt;

  @override
  int get hashCode => Object.hash(
    wobble,
    bowing,
    overshoot,
    secondPass,
    hatch,
    drawOn,
    pageTravel,
    tilt,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('wobble', wobble, defaultValue: 1))
      ..add(DoubleProperty('bowing', bowing, defaultValue: 0))
      ..add(DoubleProperty('overshoot', overshoot, defaultValue: 1))
      ..add(
        EnumProperty<SketchSecondPass>(
          'secondPass',
          secondPass,
          defaultValue: SketchSecondPass.apart,
        ),
      )
      ..add(
        DiagnosticsProperty<SketchHatch>(
          'hatch',
          hatch,
          defaultValue: SketchHatch.dense,
        ),
      )
      ..add(FlagProperty('drawOn', value: drawOn, ifFalse: 'no draw-on'))
      ..add(FlagProperty('pageTravel', value: pageTravel, ifFalse: 'no travel'))
      ..add(FlagProperty('tilt', value: tilt, ifFalse: 'no tilt'));
  }
}
