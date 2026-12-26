import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'theme.dart';

/// One UI's levers: the accent, the corners, the lines between rows, the empty
/// part over a page, the soft colour behind one, how much shows through what
/// floats, how thick a slider is, what a press does and how deep the shadows
/// are.
///
/// The same object goes in three places, and the nearest one wins, value by
/// value:
///
/// 1. the app: `OneThemeData.light(feel: OneFeel(corners: 0.5))`;
/// 2. one kind of part: that part's style on the theme;
/// 3. one part: its own `style:`.
///
/// ```dart
/// OneSliverAppBar(
///   title: const Text('Tasks'),
///   style: const OneFeel(headroom: 0).asStyle(),
/// )
/// ```
///
/// A value left null is the next place's, and in the end [standard]'s.
///
/// {@category Theme}
@immutable
class OneFeel with Diagnosticable {
  /// The levers given; the rest are the next place's.
  const OneFeel({
    this.accent,
    this.onAccent,
    this.corners,
    this.smooth,
    this.lines,
    this.headroom,
    this.glow,
    this.glass,
    this.track,
    this.press,
    this.lift,
  }) : assert(corners == null || corners >= 0),
       assert(smooth == null || smooth >= 0),
       assert(headroom == null || (headroom >= 0 && headroom <= 1)),
       assert(glow == null || glow >= 0),
       assert(track == null || track > 0),
       assert(press == null || press >= 0),
       assert(lift == null || lift >= 0);

  /// One UI as it was designed.
  static const OneFeel standard = OneFeel(
    corners: 1,
    smooth: 1,
    lines: true,
    headroom: 0.294,
    glow: 1,
    glass: OneGlass.standard,
    track: 14,
    press: 1,
    lift: 1,
  );

  /// The key a part's style gives its own levers under ([RawStyle.slots]).
  static const RawStyleSlot<OneFeel> slot = RawStyleSlot<OneFeel>(
    'one_ui.feel',
    lerp: lerp,
  );

  /// What is on, what is chosen and the main action; the theme's
  /// `OneColors.accent` when null.
  final Color? accent;

  /// Words and icons on [accent]; when null, the theme's on its own accent,
  /// and on one given here white or black, whichever shows better.
  final Color? onAccent;

  /// How round the corners are, as a multiple of the look's own: 0 is square.
  /// Pills and circles stay round until it is 0.
  final double? corners;

  /// How far the corners of groups, cards and menus run into their sides: 1 as
  /// designed, 0 a plain quarter circle. A web build without WebAssembly draws
  /// them plain whatever this says: that is much faster there.
  final double? smooth;

  /// Whether a line stands between two rows of a group.
  final bool? lines;

  /// How high the empty part over a page at rest is, with the page's name in its
  /// middle, as a share of the window's height; 0 for none.
  final double? headroom;

  /// How strong the soft colour behind a page that has one is (`OneGlow`), as
  /// a multiple of the look's own; 0 leaves the page plain.
  final double? glow;

  /// How much shows through what floats: dialogs, menus, bars, the round buttons
  /// over a page. [OneGlass.solid] makes them solid.
  final OneGlass? glass;

  /// How thick a slider's bar is. The knob grows with one over 20.
  final double? track;

  /// How much darker (in the dark look, lighter) a part gets under a finger or
  /// a pointer, and how much smaller a button under a finger, as a multiple of
  /// the look's own; 0 leaves it as it is.
  final double? press;

  /// How strong the shadows of what floats are, as a multiple of the look's
  /// own; 0 for none.
  final double? lift;

  /// This as a part's style: [slot] set to this in every state.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<OneFeel>(this)});

  /// This with [other]'s values over it where [other] gives them.
  OneFeel merge(OneFeel? other) => other == null
      ? this
      : OneFeel(
          accent: other.accent ?? accent,
          onAccent: other.accent == null
              ? other.onAccent ?? onAccent
              : other.onAccent,
          corners: other.corners ?? corners,
          smooth: other.smooth ?? smooth,
          lines: other.lines ?? lines,
          headroom: other.headroom ?? headroom,
          glow: other.glow ?? glow,
          glass: glass?.merge(other.glass) ?? other.glass,
          track: other.track ?? track,
          press: other.press ?? press,
          lift: other.lift ?? lift,
        );

  /// This with the values given changed.
  OneFeel copyWith({
    Color? accent,
    Color? onAccent,
    double? corners,
    double? smooth,
    bool? lines,
    double? headroom,
    double? glow,
    OneGlass? glass,
    double? track,
    double? press,
    double? lift,
  }) => OneFeel(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    corners: corners ?? this.corners,
    smooth: smooth ?? this.smooth,
    lines: lines ?? this.lines,
    headroom: headroom ?? this.headroom,
    glow: glow ?? this.glow,
    glass: glass ?? this.glass,
    track: track ?? this.track,
    press: press ?? this.press,
    lift: lift ?? this.lift,
  );

  /// Between [a] and [b].
  static OneFeel lerp(OneFeel a, OneFeel b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    Color? c(Color? x, Color? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : Color.lerp(x, y, t);
    return OneFeel(
      accent: c(a.accent, b.accent),
      onAccent: c(a.onAccent, b.onAccent),
      lines: t < 0.5 ? a.lines : b.lines,
      corners: l(a.corners, b.corners),
      smooth: l(a.smooth, b.smooth),
      headroom: l(a.headroom, b.headroom),
      glow: l(a.glow, b.glow),
      glass: OneGlass.lerp(a.glass, b.glass, t),
      track: l(a.track, b.track),
      press: l(a.press, b.press),
      lift: l(a.lift, b.lift),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OneFeel &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.corners == corners &&
      other.smooth == smooth &&
      other.lines == lines &&
      other.headroom == headroom &&
      other.glow == glow &&
      other.glass == glass &&
      other.track == track &&
      other.press == press &&
      other.lift == lift;

  @override
  int get hashCode => Object.hash(
    accent,
    onAccent,
    corners,
    smooth,
    lines,
    headroom,
    glow,
    glass,
    track,
    press,
    lift,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('accent', accent, defaultValue: null))
      ..add(ColorProperty('onAccent', onAccent, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('lines', lines, defaultValue: null))
      ..add(DoubleProperty('corners', corners, defaultValue: null))
      ..add(DoubleProperty('smooth', smooth, defaultValue: null))
      ..add(DoubleProperty('headroom', headroom, defaultValue: null))
      ..add(DoubleProperty('glow', glow, defaultValue: null))
      ..add(DiagnosticsProperty<OneGlass>('glass', glass, defaultValue: null))
      ..add(DoubleProperty('track', track, defaultValue: null))
      ..add(DoubleProperty('press', press, defaultValue: null))
      ..add(DoubleProperty('lift', lift, defaultValue: null));
  }
}

/// The levers of a part whose style is [style], every value but the accent
/// set: its layers' own over the theme's over [OneFeel.standard]. [own] is
/// nearer than all of them. Not exported.
OneFeel oneFeelOf(BuildContext context, {RawStyleOf? style, OneFeel? own}) {
  var out = OneFeel.standard.merge(OneTheme.of(context).feel);
  if (style != null) {
    for (final layer in style.layers.reversed) {
      final given = layer?.slots[OneFeel.slot]?.resolve(style.states);
      if (given is OneFeel) out = out.merge(given);
    }
  }
  return out.merge(own);
}
