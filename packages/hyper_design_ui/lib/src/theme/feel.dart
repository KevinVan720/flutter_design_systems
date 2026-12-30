import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'theme.dart';

/// What a card does under a finger.
///
/// {@category Theme}
enum HyperGive {
  /// It gets a little smaller and tilts toward the finger.
  both(sinks: true, tilts: true),

  /// It only gets smaller.
  sink(sinks: true, tilts: false),

  /// It only tilts.
  tilt(sinks: false, tilts: true),

  /// It doesn't move, and only gets darker.
  none(sinks: false, tilts: false);

  const HyperGive({required this.sinks, required this.tilts});

  /// Whether it gets smaller.
  final bool sinks;

  /// Whether it tilts toward the finger.
  final bool tilts;
}

/// The accent colour, the corners, the shadows, the glass and what a press
/// does, for the whole app, one kind of component or a single one.
///
/// Set it for the app with `HyperThemeData.light(feel: …)`, for one kind of
/// component in its style in the theme, and for a single one in its `style`. A
/// value that is null comes from the next of these, and at last from
/// [standard].
///
/// ```dart
/// HyperCard(
///   style: const HyperFeel(give: HyperGive.none).asStyle(),
///   onTap: open,
///   child: const Text('This week'),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HyperFeel with Diagnosticable {
  /// The given values; the others stay null.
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

  /// The values of HyperOS.
  static const HyperFeel standard = HyperFeel(
    corners: 1,
    smooth: 1,
    give: HyperGive.both,
    press: 1,
    lift: 1,
    glass: HyperGlass.full,
  );

  /// The key for these values in [RawStyle.slots].
  static const RawStyleSlot<HyperFeel> slot = RawStyleSlot<HyperFeel>(
    'hyper.feel',
    lerp: lerp,
  );

  /// The accent colour: what is on, what is chosen, and the main button. Null
  /// takes the theme's `HyperColors.accent`.
  final Color? accent;

  /// Text and icons on [accent]. If it is null, it is the theme's, or black or
  /// white on an [accent] from here.
  final Color? onAccent;

  /// The corners, as a multiple of HyperOS's own: 0 is square. Round buttons
  /// stay round until it is 0.
  final double? corners;

  /// How smoothly the corners of buttons, fields and dialogs go into their
  /// sides: 1 as in HyperOS, 0 for quarter circles.
  final double? smooth;

  /// What a card does when it is pressed.
  final HyperGive? give;

  /// How much a component changes its colour when it is hovered or pressed, as
  /// a multiple of HyperOS's own; 0 for not at all.
  final double? press;

  /// How strong the shadows are, as a multiple of HyperOS's own; 0 for none.
  final double? lift;

  /// The glass of bars, menus and dialogs; [HyperGlass.off] is for none.
  final HyperGlass? glass;

  /// A style with these settings.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<HyperFeel>(this)});

  /// A copy with the values that [other] has.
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

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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

/// The values of [HyperFeel] for a component with [style]: [own] first, then
/// the style's, then the theme's, then [HyperFeel.standard]. With the system
/// setting for more contrast there is no glass.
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
