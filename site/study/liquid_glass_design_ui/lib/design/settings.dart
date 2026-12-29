import 'package:flutter/widgets.dart' show BuildContext;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassFeel, GlassOptics, GlassStyle;
import 'package:stint_core/stint_core.dart' show LookAdjustments, LookGround, LookObject, LookSettings, LookSlider, shortNumber;

/// What Liquid Glass's app takes: the style and how tinted the glass is.
typedef SiteGlass = ({GlassStyle style, double tint});

/// Whether a reader of the documentation tries the glass over the photograph, which lies under every page then.
bool triesOverPhoto(BuildContext context) => LookAdjustments.of(context)['behind'] == 'photo';

/// What the documentation lets a reader change in Liquid Glass: first Apple's own slider, then what makes a style. A share of Apple's
/// glass reads in per cent: 100 % is Apple's.
final siteSettings = LookSettings<SiteGlass>(
  [
    // Over a plain page hardly anything of the glass is seen.
    LookGround(id: 'behind', name: 'Behind the glass', options: {'plain': 'Plain', 'photo': 'Photo'}, shows: 'photo'),
    LookSlider(
      id: 'tint',
      name: 'Glass',
      from: 0,
      to: 100,
      step: 5,
      unit: '%',
      first: 'Clear',
      last: 'Tinted',
      read: (glass) => (glass.tint + 1) * 50,
      set: (glass, value) => (style: glass.style, tint: value / 50 - 1),
      code: (_, value) => {'tintAmount': shortNumber(value / 50 - 1)},
    ),
    LookSlider(
      id: 'bend',
      name: 'Bend at the rim',
      // With less, words behind a bar run on into its own.
      from: 20,
      to: 300,
      step: 20,
      unit: '%',
      read: (glass) => glass.style.optics.thickness * 100,
      set: (glass, value) => _with(glass, thickness: value / 100),
      code: (_, value) => {'style.optics.thickness': shortNumber(value / 100)},
    ),
    LookSlider(
      id: 'frost',
      name: 'Frost',
      from: 0,
      to: 100,
      step: 5,
      unit: '%',
      // The package keeps the page behind words as blurred as Apple does: what a person sees of more frost is its milk.
      read: (glass) => glass.style.optics.milk / _ice.milk * 100,
      set: (glass, value) {
        final (:frost, :milk) = _frosted(glass, value);
        return _with(glass, frost: frost, milk: milk);
      },
      code: (glass, value) {
        final (:frost, :milk) = _frosted(glass, value);
        return {'style.optics.frost': shortNumber(frost), 'style.optics.milk': shortNumber(milk)};
      },
    ),
    LookSlider(
      id: 'move',
      name: 'Movement',
      from: 0,
      to: 110,
      step: 10,
      unit: '%',
      first: 'Stiff',
      last: 'Lively',
      where: 'Under a finger',
      read: (glass) => (glass.style.feel.stickiness * 100).clamp(0, 110),
      set: (glass, value) => (style: GlassStyle(optics: glass.style.optics, feel: _feel(value)), tint: glass.tint),
      code: (_, value) => {'style.feel': _feelCode(_feel(value))},
    ),
  ],
  objects: (glass) {
    final named = _named[glass.style];
    return {
      '': LookObject('GlassApp', given: {'style': ?named}),
      'style': LookObject('GlassStyle', given: named == null ? const {} : {'optics': '$named.optics', 'feel': '$named.feel'}),
      'style.optics': LookObject('GlassOptics', given: _written(glass.style.optics)),
    };
  },
);

/// The styles that are not Apple's own, as an app names them.
final _named = {GlassStyle.ice: 'GlassStyle.ice', GlassStyle.soapBubble: 'GlassStyle.soapBubble'};

final _ice = GlassStyle.ice.optics;

/// The frost and the milk of [glass] at [value]: at 100 as Ice's, at 0 without milk and as frosted as the style is then, Ice as Apple's.
({double frost, double milk}) _frosted(SiteGlass glass, double value) {
  final own = glass.style.optics, at = own.milk / _ice.milk, share = value / 100;
  final clear = at >= 1 ? 1.0 : (own.frost - _ice.frost * at) / (1 - at);
  double short(double value) => double.parse(value.toStringAsFixed(2));
  return (frost: short(clear + (_ice.frost - clear) * share), milk: short(_ice.milk * share));
}

SiteGlass _with(SiteGlass glass, {double? frost, double? thickness, double? milk}) {
  final own = glass.style.optics;
  return (
    style: GlassStyle(
      optics: GlassOptics(
        clarity: own.clarity,
        frost: frost ?? own.frost,
        thickness: thickness ?? own.thickness,
        rimLight: own.rimLight,
        shadow: own.shadow,
        milk: milk ?? own.milk,
        rimSoftness: own.rimSoftness,
        rimFilm: own.rimFilm,
      ),
      feel: glass.style.feel,
    ),
    tint: glass.tint,
  );
}

/// How glass moves at [value]: at 0 as Ice, which is hard, at 100 as Apple's, at 110 as Soap bubble.
GlassFeel _feel(double value) {
  final share = value / 100, rest = (1 - share).clamp(0.0, 1.0);
  double short(double value) => double.parse(value.toStringAsFixed(2));
  return GlassFeel(
    rigidity: short(1 + .4 * rest),
    bounciness: short(share > 1 ? 1 + (share - 1) / 2 : share),
    stickiness: short(share),
    growth: short(1 - rest),
  );
}

String _call(String name, Map<String, String> given) => '$name(${[for (final MapEntry(:key, :value) in given.entries) '$key: $value'].join(', ')})';

/// The parameters of [optics] that are not Apple's.
Map<String, String> _written(GlassOptics optics) {
  const apple = GlassOptics.standard;
  return {
    for (final (name, own, value) in [
      ('clarity', apple.clarity, optics.clarity),
      ('frost', apple.frost, optics.frost),
      ('thickness', apple.thickness, optics.thickness),
      ('rimLight', apple.rimLight, optics.rimLight),
      ('shadow', apple.shadow, optics.shadow),
      ('milk', apple.milk, optics.milk),
      ('rimSoftness', apple.rimSoftness, optics.rimSoftness),
      ('rimFilm', apple.rimFilm, optics.rimFilm),
    ])
      if (value != own) name: shortNumber(value),
  };
}

String _feelCode(GlassFeel feel) {
  const apple = GlassFeel.standard;
  return _call('const GlassFeel', {
    for (final (name, own, value) in [
      ('rigidity', apple.rigidity, feel.rigidity),
      ('bounciness', apple.bounciness, feel.bounciness),
      ('stickiness', apple.stickiness, feel.stickiness),
      ('growth', apple.growth, feel.growth),
    ])
      if (value != own) name: shortNumber(value),
  });
}
