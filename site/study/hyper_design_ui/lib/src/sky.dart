part of '../stint_hyper_design.dart';

/// The sky Today stands on, by day and by night. Another palette is another
/// hour: a sunset, a dusk, a dawn, or clouds.
HyperBackdrop _skyOf(HyperThemeData look, String? palette) {
  final night = look.colors.isDark, light = _lights[palette];
  // The same light is the same sky: a new one would come in over it.
  return _skies.putIfAbsent((night, light), () {
    final (shade, top, foot) = night
        ? (
            const Color(0xFF16273E),
            const Color(0xFF0D1828),
            const Color(0xFF24384F),
          )
        : (
            const Color(0xFF2B5C98),
            const Color(0xFF3F74B4),
            const Color(0xFF6B9ACB),
          );
    return HyperBackdrop(
      shade: light == null
          ? shade
          : night
          ? Color.lerp(light.shade, const Color(0xFF000000), .5)
          : light.shade,
      picture: _Sky(
        night ? 'sky_dark' : 'sky_light',
        top: top,
        foot: foot,
        deep: !night,
        light: light,
      ),
    );
  });
}

final _skies = <(bool, _Light?), HyperBackdrop>{};

/// [look] for a page in the sky, where what a plain page has in the accent is
/// white, whatever the accent is.
HyperThemeData _onSky(HyperThemeData look) => look.feel.accent == null
    ? look
    : look.copyWith(
        feel: look.feel.copyWith(
          accent: const Color(0xFFFFFFFF),
          onAccent: const Color(0xFF26303C),
        ),
      );

/// The colour of a sky at its top and at its foot, and the deep one its cards
/// have.
typedef _Light = ({Color top, Color foot, Color shade});

const _lights = <String, _Light>{
  // A sunset.
  'orange': (
    top: Color(0xFF6E6AA0),
    foot: Color(0xFFD9824E),
    shade: Color(0xFF6E4B5C),
  ),
  // A lagoon.
  'green': (
    top: Color(0xFF2F7F86),
    foot: Color(0xFF5DA98C),
    shade: Color(0xFF235F5E),
  ),
  // A dusk.
  'violet': (
    top: Color(0xFF5B5AA8),
    foot: Color(0xFFA184C6),
    shade: Color(0xFF4A4384),
  ),
  // A dawn.
  'rose': (
    top: Color(0xFF8470AE),
    foot: Color(0xFFD98CA2),
    shade: Color(0xFF714A72),
  ),
  // Clouds.
  'graphite': (
    top: Color(0xFF828B98),
    foot: Color(0xFF9FA7B1),
    shade: Color(0xFF4B5461),
  ),
};

class _Sky extends StatelessWidget {
  const _Sky(
    this.name, {
    required this.top,
    required this.foot,
    required this.deep,
    this.light,
  });

  final String name;

  /// Its colours, there before the picture is.
  final Color top, foot;

  /// Whether it is darkened: by day.
  final bool deep;

  /// What colours it; the picture's own blue when null.
  final _Light? light;

  static BoxDecoration _from(Color top, Color foot, {BlendMode? blend}) =>
      BoxDecoration(
        gradient: RawLinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, foot],
        ),
        backgroundBlendMode: blend,
      );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: _from(top, foot),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/$name.webp',
          package: 'stint_hyper_design',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(),
        ),
        // Deep enough for the small white words on it.
        if (deep)
          DecoratedBox(
            decoration: _from(const Color(0x29000000), const Color(0x52000000)),
          ),
        // It stays as light and as dark as it is.
        if (light case final light?)
          DecoratedBox(
            decoration: _from(light.top, light.foot, blend: BlendMode.color),
          ),
      ],
    ),
  );
}
