import 'dart:ui' show Color, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'theme.dart';

/// The accent colour, the corners, the shadows, the space above a page and
/// other values, for the whole app, one kind of component or a single one.
///
/// Set them for the app with `OneThemeData.light(feel: …)`, for one kind of
/// component in its style in the theme, and for a single one in its `style`. A
/// value that is null comes from the next of these, and at last from
/// [standard].
///
/// ```dart
/// OneSliverAppBar(
///   title: const Text('Tasks'),
///   style: const OneFeel(headroom: 0).asStyle(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class OneFeel with Diagnosticable {
  /// The given values; the others stay null.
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

  /// The values of One UI.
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

  /// The key for these values in [RawStyle.slots].
  static const RawStyleSlot<OneFeel> slot = RawStyleSlot<OneFeel>(
    'one_ui.feel',
    lerp: lerp,
  );

  /// The accent colour: what is on, what is chosen, and the main button. Null
  /// takes the theme's `OneColors.accent`.
  final Color? accent;

  /// Text and icons on [accent]. If it is null, it is the theme's, or black or
  /// white on an [accent] from here.
  final Color? onAccent;

  /// The corners, as a multiple of One UI's own: 0 is square. Round buttons
  /// stay round until it is 0.
  final double? corners;

  /// How smoothly the corners of groups, cards and menus go into their sides: 1
  /// as in One UI, 0 for quarter circles. A web build without WebAssembly
  /// always has quarter circles, which are much faster there.
  final double? smooth;

  /// Whether there are lines between the rows of a group.
  final bool? lines;

  /// The height of the empty space above a page with its large title, as a
  /// share of the window's height; 0 for none.
  final double? headroom;

  /// How strong a `OneGlow` is, as a multiple of One UI's own; 0 for none.
  final double? glow;

  /// How much of what is behind them shows through dialogs, menus, bars and
  /// round buttons above a page; nothing with [OneGlass.solid].
  final OneGlass? glass;

  /// The height of a slider's bar. The knob grows with one above 20.
  final double? track;

  /// How much a component changes its colour when it is hovered or pressed, and
  /// how much smaller a button gets, as a multiple of One UI's own; 0 for not
  /// at all.
  final double? press;

  /// How strong the shadows are, as a multiple of One UI's own; 0 for none.
  final double? lift;

  /// A style with these settings.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<OneFeel>(this)});

  /// A copy with the values that [other] has.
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

  /// A copy with the given values replaced.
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

  /// Between [a] and [b] at [t].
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

/// The values of [OneFeel] for a component with [style]: [own] first, then the
/// style's, then the theme's, then [OneFeel.standard].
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
