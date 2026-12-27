import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The levers of the light: how much of it there is, how far a panel hangs
/// from the wall, how far the light goes, how strong each of the two lamps
/// is, and what a pointer, a press and work do to it.
///
/// The same object goes in three places, and the nearest one wins, value by
/// value:
///
/// 1. the app: `BacklitThemeData.dark(effects: BacklitEffects.quiet)`;
/// 2. one kind of part: that part's style on the theme;
/// 3. one part: its own `style:`.
///
/// ```dart
/// BacklitButton.primary(
///   style: const BacklitEffects(light: 0.5).asStyle(),
///   onPressed: save,
///   child: const Text('Save'),
/// )
/// ```
///
/// A value left null is the next place's, and in the end [full]'s. [quiet] and
/// [plain] are sets of values; an app writes its own the same way.
///
/// With [light] at 0 there is no light, and the program that draws it is never
/// asked: what is chosen stands on a panel, the main action has a line round
/// it, what is on is filled, what is in use has a line, and what is wrong
/// keeps its red. Those forms are also what someone who asks the system for
/// more contrast gets, whatever is set here.
///
/// {@category Theme}
@immutable
class BacklitEffects with Diagnosticable {
  /// The values given; one left null is the next place's.
  const BacklitEffects({
    this.light,
    this.gap,
    this.reach,
    this.upper,
    this.lower,
    this.hover,
    this.press,
    this.run,
  }) : assert(light == null || light >= 0),
       assert(gap == null || gap > 0),
       assert(reach == null || reach >= 0),
       assert(upper == null || upper >= 0),
       assert(lower == null || lower >= 0),
       assert(hover == null || hover >= 0),
       assert(press == null || (press >= 0 && press <= 1)),
       assert(run == null || run >= 0);

  /// The light as it was designed.
  static const BacklitEffects full = BacklitEffects(
    light: 1,
    gap: 1,
    reach: 1,
    upper: 1,
    lower: 1,
    hover: 1,
    press: 1,
    run: 1,
  );

  /// Half of it, closer to the pieces. For a page people read or work in for
  /// hours.
  static const BacklitEffects quiet = BacklitEffects(
    light: 0.4,
    gap: 0.8,
    reach: 0.6,
    run: 0.7,
  );

  /// No light: flat walls, panels and openings, and every state in its form
  /// without it.
  static const BacklitEffects plain = BacklitEffects(light: 0);

  /// The key a part's style gives its own effects under ([RawStyle.slots]).
  static const RawStyleSlot<BacklitEffects> slot = RawStyleSlot<BacklitEffects>(
    'backlit.effects',
    lerp: lerp,
  );

  /// How bright the light is: 1 as the look was designed, 0 none.
  final double? light;

  /// How far a panel hangs from the wall, as a multiple of the look's own: a
  /// small gap makes a narrow, bright light, a large one a wide, soft one.
  final double? gap;

  /// How far the faint part of the light goes over the wall, as a multiple of
  /// the look's own; 0 leaves what is close to the panel.
  final double? reach;

  /// How strong the lamp above and at the start is; 0 puts it out.
  final double? upper;

  /// How strong the lamp below and at the end is; 0 puts it out.
  final double? lower;

  /// How much light a pointer brings to the edge it is close to; 0 none, and
  /// the piece's fill says it.
  final double? hover;

  /// How far a press pushes the panel to the wall: 1 as the look was designed,
  /// 0 not at all.
  final double? press;

  /// How fast light runs round a part at work; 0 holds it still, and no frame
  /// is drawn for it.
  final double? run;

  /// This as a part's style: [slot] set to this in every state.
  RawStyle asStyle() =>
      RawStyle(slots: {slot: WidgetStatePropertyAll<BacklitEffects>(this)});

  /// This with [other]'s values over it where [other] gives them.
  BacklitEffects merge(BacklitEffects? other) => other == null
      ? this
      : copyWith(
          light: other.light,
          gap: other.gap,
          reach: other.reach,
          upper: other.upper,
          lower: other.lower,
          hover: other.hover,
          press: other.press,
          run: other.run,
        );

  /// This with the values given changed.
  BacklitEffects copyWith({
    double? light,
    double? gap,
    double? reach,
    double? upper,
    double? lower,
    double? hover,
    double? press,
    double? run,
  }) => BacklitEffects(
    light: light ?? this.light,
    gap: gap ?? this.gap,
    reach: reach ?? this.reach,
    upper: upper ?? this.upper,
    lower: lower ?? this.lower,
    hover: hover ?? this.hover,
    press: press ?? this.press,
    run: run ?? this.run,
  );

  /// Between [a] and [b].
  static BacklitEffects lerp(BacklitEffects a, BacklitEffects b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    double? l(double? x, double? y) =>
        x == null || y == null ? (t < 0.5 ? x : y) : lerpDouble(x, y, t);
    return BacklitEffects(
      light: l(a.light, b.light),
      gap: l(a.gap, b.gap),
      reach: l(a.reach, b.reach),
      upper: l(a.upper, b.upper),
      lower: l(a.lower, b.lower),
      hover: l(a.hover, b.hover),
      press: l(a.press, b.press),
      run: l(a.run, b.run),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BacklitEffects &&
      other.light == light &&
      other.gap == gap &&
      other.reach == reach &&
      other.upper == upper &&
      other.lower == lower &&
      other.hover == hover &&
      other.press == press &&
      other.run == run;

  @override
  int get hashCode =>
      Object.hash(light, gap, reach, upper, lower, hover, press, run);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('light', light, defaultValue: null))
      ..add(DoubleProperty('gap', gap, defaultValue: null))
      ..add(DoubleProperty('reach', reach, defaultValue: null))
      ..add(DoubleProperty('upper', upper, defaultValue: null))
      ..add(DoubleProperty('lower', lower, defaultValue: null))
      ..add(DoubleProperty('hover', hover, defaultValue: null))
      ..add(DoubleProperty('press', press, defaultValue: null))
      ..add(DoubleProperty('run', run, defaultValue: null));
  }
}

/// The light of a part whose style is [style], every value set: its layers'
/// own over the theme's over [BacklitEffects.full], and none under Increase
/// Contrast. [own] is nearer than all of them. Not exported.
BacklitEffects backlitEffectsOf(
  BuildContext context, {
  RawStyleOf? style,
  BacklitEffects? own,
}) {
  var out = BacklitEffects.full.merge(BacklitTheme.of(context).effects);
  if (style != null) {
    for (final layer in style.layers.reversed) {
      final given = layer?.slots[BacklitEffects.slot]?.resolve(style.states);
      if (given is BacklitEffects) out = out.merge(given);
    }
  }
  out = out.merge(own);
  final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
  return contrast ? out.copyWith(light: 0) : out;
}
