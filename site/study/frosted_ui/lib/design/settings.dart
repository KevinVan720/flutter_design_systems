import 'package:frosted_ui/frosted_ui.dart';
import 'package:stint_core/stint_core.dart'
    show
        LookChoice,
        LookSettings,
        LookSlider,
        cornersAt,
        cornersCode,
        shortNumber;
import 'package:ui_core/ui_core.dart'
    show RawBand, RawCorner, RawCornerScale, RawShapeRanges;

/// What the documentation lets a reader change in Frosted Glass. A share of the
/// look's own reads in per cent: 100 % is Frosted Glass as it ships.
final siteSettings = LookSettings<FrostedThemeData>([
  LookChoice(
    id: 'behind',
    name: 'Background',
    options: const {
      'dawn': 'Dawn',
      'wash': 'Wash',
      'photo': 'Photo',
      'plain': 'Plain',
    },
    read: _behind,
    set: (theme, value) => value == _behind(theme)
        ? theme
        : theme.copyWith(backdrop: _backdrop(theme, value)),
    code: (_, value) => {'backdrop': _backdrops[value]!},
  ),
  LookChoice(
    id: 'glass',
    name: 'Glass',
    where: 'Clearest over the photo',
    options: const {
      'ultraThin': 'Clear',
      'thin': 'Thin',
      'regular': 'Regular',
      'thick': 'Thick',
      'ultraThick': 'Milky',
    },
    read: (theme) => theme.thickness.name,
    set: (theme, value) =>
        theme.copyWith(thickness: FrostedGlassThickness.values.byName(value)),
    code: (_, value) => {'thickness': 'FrostedGlassThickness.$value'},
  ),
  LookSlider(
    id: 'corner',
    name: 'Corner radius',
    from: 4,
    to: 16,
    step: 1,
    unit: ' px',
    read: (theme) => theme.shapeScheme.corners.small,
    set: (theme, value) => theme.copyWith(
      shapeScheme: theme.shapeScheme.copyWith(corners: _corners(theme, value)),
    ),
    code: (theme, value) =>
        cornersCode('shapeScheme.corners', _corners(theme, value)),
  ),
  LookSlider(
    id: 'grain',
    name: 'Grain',
    from: 0,
    to: 9,
    step: 1,
    first: 'None',
    last: 'Coarse',
    read: (theme) => theme.grain.amount * 100,
    set: (theme, value) => theme.copyWith(grain: _grain(theme, value)),
    code: (theme, value) => {
      'grain': value == 0
          ? 'FrostedGrain.none'
          : 'const FrostedGrain(amount: ${shortNumber(value / 100)}, scale: ${shortNumber(_grain(theme, value).scale)})',
    },
  ),
  LookSlider(
    id: 'edge',
    name: 'Edge light',
    note: 'Clearest in dark mode',
    // Under it a tick box has no ring in dark mode.
    from: 50,
    to: 250,
    step: 10,
    unit: '%',
    read: (theme) => theme.rim.strength * 100,
    set: (theme, value) =>
        theme.copyWith(rim: theme.rim.copyWith(strength: value / 100)),
    code: (_, value) => {'rim.strength': shortNumber(value / 100)},
  ),
], compact: 'FrostedDensity.compact');

/// The photograph a reader sees the glass over.
const _photo = AssetImage(
  'assets/photographs/meadow.webp',
  package: 'stint_frosted',
);

String _behind(FrostedThemeData theme) => switch (theme.backdrop) {
  FrostedBackdrop(kind: FrostedBackdropKind.plain) => 'plain',
  FrostedBackdrop(
    kind: FrostedBackdropKind.decoration,
    decoration: BoxDecoration(image: null),
  ) =>
    'wash',
  FrostedBackdrop(
    kind: FrostedBackdropKind.decoration || FrostedBackdropKind.image,
  ) =>
    'photo',
  _ => 'dawn',
};

FrostedBackdrop _backdrop(FrostedThemeData theme, String value) =>
    switch (value) {
      'plain' => const FrostedBackdrop.plain(),
      'photo' => const FrostedBackdrop.decoration(
        // Held at its top: a page scrolls over its sky.
        BoxDecoration(
          image: DecorationImage(
            image: _photo,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        brightness: Brightness.light,
      ),
      'wash' => FrostedBackdrop.decoration(
        BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(
                theme.lights.lilac.withValues(alpha: theme.isDark ? 0.3 : 1),
                theme.colorScheme.background,
              ),
              Color.alphaBlend(
                theme.lights.rose.withValues(alpha: theme.isDark ? 0.3 : 1),
                theme.colorScheme.background,
              ),
              Color.alphaBlend(
                theme.lights.peach.withValues(alpha: theme.isDark ? 0.3 : 1),
                theme.colorScheme.background,
              ),
            ],
          ),
        ),
      ),
      _ => const FrostedBackdrop.dawn(),
    };

const _backdrops = {
  'dawn': 'const FrostedBackdrop.dawn()',
  'wash': 'FrostedBackdrop.decoration(BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.alphaBlend(theme.lights.lilac.withValues(alpha: theme.isDark ? 0.3 : 1), theme.colorScheme.background), Color.alphaBlend(theme.lights.rose.withValues(alpha: theme.isDark ? 0.3 : 1), theme.colorScheme.background), Color.alphaBlend(theme.lights.peach.withValues(alpha: theme.isDark ? 0.3 : 1), theme.colorScheme.background)])))',
  'photo': "const FrostedBackdrop.decoration(BoxDecoration(image: DecorationImage(image: AssetImage('assets/photo.jpg'), fit: BoxFit.cover, alignment: Alignment.topCenter)), brightness: Brightness.light)",
  'plain': 'const FrostedBackdrop.plain()',
};

FrostedGrain _grain(FrostedThemeData theme, double value) => value == 0
    ? FrostedGrain.none
    : FrostedGrain(
        amount: value / 100,
        scale: theme.grain.isNone ? 2 : theme.grain.scale,
      );

RawCornerScale _corners(FrostedThemeData theme, double value) => cornersAt(
  theme.shapeScheme.corners,
  value,
  step: RawCorner.small,
  ranges: const RawShapeRanges(
    extraSmall: RawBand(0, 8),
    small: RawBand(0, 16),
    medium: RawBand(0, 19),
    large: RawBand(0, 28),
    extraLarge: RawBand(0, 34),
  ),
);
