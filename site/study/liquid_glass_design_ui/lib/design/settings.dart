import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart' show GlassStyle;
import 'package:stint_core/stint_core.dart' show LookObject, LookSettings, LookSlider, shortNumber;

/// What Liquid Glass's app takes: the style and how tinted the glass is.
typedef SiteGlass = ({GlassStyle style, double tint});

/// What the documentation lets a reader change in Liquid Glass: how tinted the glass is, which is all that Apple lets one set.
final siteSettings = LookSettings<SiteGlass>(
  [
    LookSlider(
      id: 'tint',
      name: 'Tint',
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
  ],
  objects: (glass) => {
    '': LookObject('GlassApp', given: {'style': ?_named[glass.style]}),
  },
);

/// The styles that are not Apple's own, as an app names them.
final _named = {GlassStyle.ice: 'GlassStyle.ice', GlassStyle.soapBubble: 'GlassStyle.soapBubble'};
