import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'theme.dart';

/// How a card gives way under a finger.
///
/// {@category Theme}
enum HyperGive {
  /// It sinks a little and tilts toward the finger.
  both(sinks: true, tilts: true),

  /// It only sinks.
  sink(sinks: true, tilts: false),

  /// It only tilts.
  tilt(sinks: false, tilts: true),

  /// It stays where it is and gets darker.
  none(sinks: false, tilts: false);

  const HyperGive({required this.sinks, required this.tilts});

  /// Whether it gets smaller.
  final bool sinks;

  /// Whether the side under the finger goes down.
  final bool tilts;
}

/// Hyper's levers: the accent, the corners, how a card gives way, how much a
/// press darkens, how deep the shadows are and how clear the glass is.
///
/// The same object goes in three places, and the nearest one wins, value by
/// value:
///
/// 1. the app: `HyperThemeData.light(feel: HyperFeel(corners: 0.5))`;
/// 2. one kind of part: that part's style on the theme;
/// 3. one part: its own `style:`.
///
/// ```dart
/// HyperCard(
///   style: const HyperFeel(give: HyperGive.none).asStyle(),
///   onTap: open,
///   child: const Text('This week'),
/// )
/// ```
///
/// A value left null is the next place's, and in the end [standard]'s.
///
/// {@category Theme}
@immutable
class HyperFeel with Diagnosticable {
  /// The levers given; the rest are the next place's.
  const HyperFeel({
    this.accent,
    this.onAccent,
    this.corners,
    this.smooth,
    this.give,
    this.press,
    this.lift,
    this.glass,
  }) : assert(corners == null || corners >= 0),
       assert(smooth == null || smooth >= 0),
       assert(press == null || press >= 0),
       assert(lift == null || lift >= 0);

  /// Hyper as it was designed.
  static const HyperFeel standard = HyperFeel(
    corners: 1,
    smooth: 1,
    give: HyperGive.both,
    press: 1,
    lift: 1,
    glass: HyperGlass.full,
  );

  /// The key a part's style gives its own levers under ([RawStyle.slots]).
  static const RawStyleSlot<HyperFeel> slot = RawStyleSlot<HyperFeel>(
    'hyper.feel',
    lerp: lerp,
  );

  /// What is on, what is chosen and the main action; the theme's
  /// `HyperColors.accent` when null.
  final Color? accent;

  /// Words and icons on [accent]; when null, the theme's on its own accent,
  /// and on one given here white or black, whichever shows better.
  final Color? onAccent;

  /// How round the corners are, as a multiple of the look's own: 0 is square.
  /// Pills and circles stay round until it is 0.
  final double? corners;

  /// How smoothly the corners of buttons, fields, tiles and dialogs run into
  /// their sides: 1 as designed, 0 a plain quarter circle.
  final double? smooth;

  /// How a card that is pressed gives way.
  final HyperGive? give;

  /// How much darker (in the dark look, lighter) a part gets under a finger or
  /// a pointer, as a multiple of the look's own; 0 leaves it as it is.
  final double? press;

  /// How strong the shadows of what floats are, as a multiple of the look's
  /// own; 0 for none.
  final double? lift;

  /// The glass of what floats; [HyperGlass.off] makes it solid.
  final HyperGlass? glass;

  /// This as a part's style: [slot] set to this in every state.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<HyperFeel>(this)});

  /// This with [other]'s values over it where [other] gives them.
  HyperFeel merge(HyperFeel? other) => other == null
      ? this
      : HyperFeel(
          accent: other.accent ?? accent,
          onAccent: other.accent == null
              ? other.onAccent ?? onAccent
              : other.onAccent,
          corners: other.corners ?? corners,
          smooth: other.smooth ?? smooth,
          give: other.give ?? give,
          press: other.press ?? press,
          lift: other.lift ?? lift,
          glass: glass?.merge(other.glass) ?? other.glass,
        );

  /// This with the values given changed.
  HyperFeel copyWith({
    Color? accent,
    Color? onAccent,
    double? corners,
    double? smooth,
    HyperGive? give,
    double? press,
    double? lift,
    HyperGlass? glass,
  }) => HyperFeel(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    corners: corners ?? this.corners,
    smooth: smooth ?? this.smooth,
    give: give ?? this.give,
    press: press ?? this.press,
    lift: lift ?? this.lift,
    glass: glass ?? this.glass,
  );

  /// Between [a] and [b].
  static HyperFeel lerp(HyperFeel a, HyperFeel b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    Color? c(Color? x, Color? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : Color.lerp(x, y, t);
    return HyperFeel(
      accent: c(a.accent, b.accent),
      onAccent: c(a.onAccent, b.onAccent),
      corners: l(a.corners, b.corners),
      smooth: l(a.smooth, b.smooth),
      give: t < 0.5 ? a.give : b.give,
      press: l(a.press, b.press),
      lift: l(a.lift, b.lift),
      glass: HyperGlass.lerp(a.glass, b.glass, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyperFeel &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.corners == corners &&
      other.smooth == smooth &&
      other.give == give &&
      other.press == press &&
      other.lift == lift &&
      other.glass == glass;

  @override
  int get hashCode =>
      Object.hash(accent, onAccent, corners, smooth, give, press, lift, glass);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('accent', accent, defaultValue: null))
      ..add(ColorProperty('onAccent', onAccent, defaultValue: null))
      ..add(DoubleProperty('corners', corners, defaultValue: null))
      ..add(DoubleProperty('smooth', smooth, defaultValue: null))
      ..add(EnumProperty<HyperGive>('give', give, defaultValue: null))
      ..add(DoubleProperty('press', press, defaultValue: null))
      ..add(DoubleProperty('lift', lift, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperGlass>('glass', glass, defaultValue: null),
      );
  }
}

/// The levers of a part whose style is [style], every value but the accent
/// set: its layers' own over the theme's over [HyperFeel.standard]. [own] is
/// nearer than all of them. Someone who asks for more contrast gets no glass.
/// Not exported.
HyperFeel hyperFeelOf(
  BuildContext context, {
  RawStyleOf? style,
  HyperFeel? own,
}) {
  var out = HyperFeel.standard.merge(HyperTheme.of(context).feel);
  if (style != null) {
    for (final layer in style.layers.reversed) {
      final given = layer?.slots[HyperFeel.slot]?.resolve(style.states);
      if (given is HyperFeel) out = out.merge(given);
    }
  }
  out = out.merge(own);
  return MediaQuery.maybeHighContrastOf(context) ?? false
      ? out.copyWith(glass: HyperGlass.off)
      : out;
}
