import 'package:gloss_ui/gloss_ui.dart';
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, cornersAt, cornersCode;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Gloss.
final siteSettings = LookSettings<GlossThemeData>([
  LookChoice(
    id: 'shine',
    name: 'Shine',
    options: const {
      'matte': 'Matte',
      'satin': 'Satin',
      'glossy': 'Glossy',
      'candy': 'Candy',
    },
    read: _shine,
    set: (theme, value) =>
        value == _shine(theme) ? theme : theme.copyWith(glaze: _glazes[value]),
    code: (_, value) => {'glaze': 'GlossGlaze.$value'},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    note: 'Buttons stay round',
    from: 3,
    to: 24,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
    code: (theme, value) =>
        cornersCode('shapeScheme.corners', _corners(theme, value)),
  ),
  LookChoice(
    id: 'page',
    name: 'Page',
    options: const {
      'plain': 'Plain',
      'brushed': 'Brushed',
      'linen': 'Linen',
      'pinstripes': 'Pinstripes',
    },
    read: _page,
    set: (theme, value) => value == _page(theme)
        ? theme
        : theme.copyWith(
            pageTexture: _textures[value] ?? GlossPageTexture.pinstripes(),
          ),
    code: (_, value) => {
      'pageTexture':
          'GlossPageTexture.$value${value == 'pinstripes' ? '()' : ''}',
    },
  ),
], compact: 'GlossDensity.compact');

const _glazes = {
  'matte': GlossGlaze.matte,
  'satin': GlossGlaze.satin,
  'glossy': GlossGlaze.glossy,
  'candy': GlossGlaze.candy,
};

/// The nearest of [_glazes], by how much the shine bends round a face.
String _shine(GlossThemeData theme) => switch (theme.glaze.lens) {
  0 => 'matte',
  < .8 => 'satin',
  < 1.2 => 'glossy',
  _ => 'candy',
};

const _textures = {
  'plain': GlossPageTexture.plain,
  'brushed': GlossPageTexture.brushed,
  'linen': GlossPageTexture.linen,
};

String _page(GlossThemeData theme) =>
    _textures.entries
        .where((entry) => identical(entry.value, theme.pageTexture))
        .firstOrNull
        ?.key ??
    'pinstripes';

RawCornerScale _corners(GlossThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 24),
    medium: RawBand(0, 28),
    large: RawBand(0, 30),
    extraLarge: RawBand(0, 36),
  ),
);
