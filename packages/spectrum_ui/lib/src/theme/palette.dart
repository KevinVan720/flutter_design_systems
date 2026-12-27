// The colours are those of Spectrum 2 in React Spectrum.
// Copyright Adobe, Apache License 2.0; changed into Dart.
// See THIRD_PARTY_NOTICES.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The eighteen hues beside grey. Any of them can be an app's accent, and any
/// can mark a category.
///
/// ```dart
/// SpectrumThemeData.light(accent: SpectrumHue.indigo)
/// ```
///
/// {@category Theme}
enum SpectrumHue {
  /// Blue, the accent when a theme names none.
  blue(fill: (900, 800), mark: (800, 900)),

  /// Brown.
  brown(fill: (900, 800), mark: (800, 900)),

  /// Celery.
  celery(fill: (600, 900), mark: (700, 800)),

  /// Chartreuse.
  chartreuse(fill: (500, 1000), mark: (600, 900)),

  /// Cinnamon.
  cinnamon(fill: (900, 800), mark: (800, 900)),

  /// Cyan.
  cyan(fill: (900, 800), mark: (600, 900)),

  /// Fuchsia.
  fuchsia(fill: (900, 800), mark: (800, 900)),

  /// Green.
  green(fill: (900, 800), mark: (700, 800)),

  /// Indigo.
  indigo(fill: (900, 800), mark: (800, 900)),

  /// Magenta.
  magenta(fill: (900, 800), mark: (800, 900)),

  /// Orange.
  orange(fill: (600, 900), mark: (700, 900)),

  /// Pink.
  pink(fill: (900, 800), mark: (800, 900)),

  /// Purple.
  purple(fill: (900, 800), mark: (800, 900)),

  /// Red.
  red(fill: (900, 800), mark: (800, 700)),

  /// Seafoam.
  seafoam(fill: (900, 800), mark: (700, 800)),

  /// Silver.
  silver(fill: (900, 800), mark: (800, 900)),

  /// Turquoise.
  turquoise(fill: (900, 800), mark: (800, 900)),

  /// Yellow.
  yellow(fill: (400, 1100), mark: (600, 1100));

  const SpectrumHue({required this.fill, required this.mark});

  /// The step that fills a piece, in light and in dark.
  final (int, int) fill;

  /// The step that draws a dot or a small mark, in light and in dark.
  final (int, int) mark;
}

/// One colour from pale to deep in steps of 100. In the dark look the steps run
/// the other way, so that a step has the same part in both.
///
/// ```dart
/// final edge = SpectrumTheme.of(context).colors.accent[800];
/// ```
///
/// {@category Theme}
@immutable
class SpectrumRamp {
  /// The sixteen steps of a hue, 100 to 1600.
  const SpectrumRamp(this._colors) : _isGray = false;

  /// The thirteen steps of grey: 25, 50, 75, then 100 to 1000.
  const SpectrumRamp.gray(this._colors) : _isGray = true;

  /// A ramp round an app's own [color], which stands where the light look
  /// ([dark] false) or the dark one fills a button. The steps round it are as
  /// light as those of Spectrum's hues.
  factory SpectrumRamp.from(Color color, {bool dark = false}) {
    final model = (dark ? SpectrumPalette.dark : SpectrumPalette.light)
        .hues[SpectrumHue.blue]!;
    final (l, a, b) = _toLab(color);
    final own = dark ? 700 : 900;
    final (lOwn, _, _) = _toLab(model[own]);
    return SpectrumRamp([
      for (var step = 100; step <= 1600; step += 100)
        if (step == own)
          color
        else
          () {
            final (lStep, aStep, bStep) = _toLab(model[step]);
            // The distance to the given colour fades toward both ends.
            final near = 1 - math.min(1, (step - own).abs() / 700);
            final (_, aModel, bModel) = _toLab(model[own]);
            final full = math.sqrt(aModel * aModel + bModel * bModel);
            final share = math.sqrt(aStep * aStep + bStep * bStep) / full;
            return _fromLab(
              (lStep + (l - lOwn) * near).clamp(0.0, 1.0),
              a * share,
              b * share,
            );
          }(),
    ]);
  }

  final List<Color> _colors;
  final bool _isGray;

  static int _index(int step, {required bool gray}) => switch (step) {
    25 when gray => 0,
    50 when gray => 1,
    75 when gray => 2,
    _ => step ~/ 100 + (gray ? 2 : -1),
  };

  /// The colour at [step].
  Color operator [](int step) => _colors[_index(step, gray: _isGray)];

  /// The next step after [step], as a control takes it under a pointer.
  Color after(int step) =>
      _colors[math.min(_index(step, gray: _isGray) + 1, _colors.length - 1)];

  /// This ramp for someone who asks for more contrast, in the [dark] look or in
  /// the light one: what fills a piece and what writes words stand further from
  /// what is on them and round them.
  SpectrumRamp strong({required bool dark}) => _isGray
      ? this
      : SpectrumRamp([
          for (var step = 100; step <= 1600; step += 100)
            this[_strongStep(step, dark: dark)],
        ]);

  static int _strongStep(int step, {required bool dark}) {
    if (!dark) return step < 700 ? step : math.min(step + 200, 1600);
    return switch (step) {
      600 => 400,
      700 || 800 => 500,
      >= 900 => math.min(step + 300, 1600),
      _ => step,
    };
  }

  /// Between [a] and [b].
  static SpectrumRamp lerp(SpectrumRamp a, SpectrumRamp b, double t) {
    if (identical(a, b) || a == b) return a;
    final colors = [
      for (var i = 0; i < a._colors.length; i++)
        Color.lerp(a._colors[i], b._colors[i], t)!,
    ];
    return a._isGray ? SpectrumRamp.gray(colors) : SpectrumRamp(colors);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumRamp && listEquals(other._colors, _colors);

  @override
  int get hashCode => Object.hashAll(_colors);
}

// Oklab, in which equal steps look equally far apart.
(double, double, double) _toLab(Color c) {
  double line(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final (r, g, b) = (line(c.r), line(c.g), line(c.b));
  final l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Color _fromLab(double lightness, double a, double b) {
  // A colour no screen shows gives up some of its strength, not its lightness.
  for (var share = 1.0; ; share -= 0.05) {
    final (x, y) = (a * share, b * share);
    double cube(double v) => v * v * v;
    final l = cube(lightness + 0.3963377774 * x + 0.2158037573 * y);
    final m = cube(lightness - 0.1055613458 * x - 0.0638541728 * y);
    final s = cube(lightness - 0.0894841775 * x - 1.2914855480 * y);
    final red = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s;
    final green = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s;
    final blue = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s;
    final fits = [red, green, blue].every((v) => v > -0.001 && v < 1.001);
    if (!fits && share > 0.05) continue;
    double gamma(double v) {
      final c = v.clamp(0.0, 1.0);
      return c <= 0.0031308
          ? c * 12.92
          : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;
    }

    return Color.from(
      alpha: 1,
      red: gamma(red),
      green: gamma(green),
      blue: gamma(blue),
    );
  }
}

/// Spectrum's grey and its eighteen hues, each in steps.
///
/// {@category Theme}
@immutable
class SpectrumPalette {
  /// Every ramp given.
  const SpectrumPalette({required this.gray, required this.hues});

  /// The light look's colours.
  static const SpectrumPalette light = SpectrumPalette(
    gray: SpectrumRamp.gray([
      Color(0xFFFFFFFF),
      Color(0xFFF8F8F8),
      Color(0xFFF3F3F3),
      Color(0xFFE9E9E9),
      Color(0xFFE1E1E1),
      Color(0xFFDADADA),
      Color(0xFFC6C6C6),
      Color(0xFF8F8F8F),
      Color(0xFF717171),
      Color(0xFF505050),
      Color(0xFF292929),
      Color(0xFF131313),
      Color(0xFF000000),
    ]),
    hues: {
      SpectrumHue.blue: SpectrumRamp([
        Color(0xFFF5F9FF),
        Color(0xFFE5F0FE),
        Color(0xFFCBE2FE),
        Color(0xFFACCFFD),
        Color(0xFF8EB9FC),
        Color(0xFF729EFD),
        Color(0xFF5D89FF),
        Color(0xFF4B75FF),
        Color(0xFF3B63FB),
        Color(0xFF274DEA),
        Color(0xFF1D3ECF),
        Color(0xFF1532AD),
        Color(0xFF10288C),
        Color(0xFF0C1F69),
        Color(0xFF0E1843),
        Color(0xFF070B1E),
      ]),
      SpectrumHue.brown: SpectrumRamp([
        Color(0xFFFCF7F2),
        Color(0xFFF7EEE1),
        Color(0xFFEFDDC3),
        Color(0xFFE5C89D),
        Color(0xFFD6B17B),
        Color(0xFFBE9B68),
        Color(0xFFAB8A5A),
        Color(0xFF9A7B4D),
        Color(0xFF8B6D42),
        Color(0xFF775B32),
        Color(0xFF674C23),
        Color(0xFF583D15),
        Color(0xFF463111),
        Color(0xFF34250D),
        Color(0xFF261A09),
        Color(0xFF100C04),
      ]),
      SpectrumHue.celery: SpectrumRamp([
        Color(0xFFEBFFDC),
        Color(0xFFC5FF9C),
        Color(0xFF9DF75C),
        Color(0xFF81E43A),
        Color(0xFF6ECE2A),
        Color(0xFF5DB41F),
        Color(0xFF52A119),
        Color(0xFF489014),
        Color(0xFF408111),
        Color(0xFF346D0C),
        Color(0xFF2C5C09),
        Color(0xFF234B06),
        Color(0xFF1B3C03),
        Color(0xFF132E00),
        Color(0xFF0C2100),
        Color(0xFF040F00),
      ]),
      SpectrumHue.chartreuse: SpectrumRamp([
        Color(0xFFF6FBDE),
        Color(0xFFEAF6AD),
        Color(0xFFD0EC46),
        Color(0xFFB6DB00),
        Color(0xFFA3C400),
        Color(0xFF8FAC00),
        Color(0xFF809900),
        Color(0xFF728900),
        Color(0xFF667A00),
        Color(0xFF566700),
        Color(0xFF495700),
        Color(0xFF3C4700),
        Color(0xFF2F3900),
        Color(0xFF232B00),
        Color(0xFF191E00),
        Color(0xFF0B0E00),
      ]),
      SpectrumHue.cinnamon: SpectrumRamp([
        Color(0xFFFDF7F3),
        Color(0xFFF9ECE5),
        Color(0xFFF4DACB),
        Color(0xFFEDC4AC),
        Color(0xFFE5AA88),
        Color(0xFFD4916C),
        Color(0xFFC67E58),
        Color(0xFFB86D46),
        Color(0xFFAA5E38),
        Color(0xFF934D2B),
        Color(0xFF803E20),
        Color(0xFF6E3015),
        Color(0xFF5C230B),
        Color(0xFF481906),
        Color(0xFF341204),
        Color(0xFF180802),
      ]),
      SpectrumHue.cyan: SpectrumRamp([
        Color(0xFFEEFAFE),
        Color(0xFFD9F4FD),
        Color(0xFFB7E7FC),
        Color(0xFF8AD5FF),
        Color(0xFF5CC0FF),
        Color(0xFF30A7FE),
        Color(0xFF1D95E7),
        Color(0xFF1286CD),
        Color(0xFF0B78B3),
        Color(0xFF046691),
        Color(0xFF005779),
        Color(0xFF004762),
        Color(0xFF00394E),
        Color(0xFF002B3B),
        Color(0xFF001F2B),
        Color(0xFF000E14),
      ]),
      SpectrumHue.fuchsia: SpectrumRamp([
        Color(0xFFFEF6FF),
        Color(0xFFFDE9FF),
        Color(0xFFFAD3FF),
        Color(0xFFF7B5FF),
        Color(0xFFF393FF),
        Color(0xFFEC69FF),
        Color(0xFFDF4DF5),
        Color(0xFFC844DC),
        Color(0xFFB539C8),
        Color(0xFF9C28AF),
        Color(0xFF871B9A),
        Color(0xFF710F83),
        Color(0xFF5C046D),
        Color(0xFF480058),
        Color(0xFF360042),
        Color(0xFF1D0023),
      ]),
      SpectrumHue.green: SpectrumRamp([
        Color(0xFFEDFCF1),
        Color(0xFFD7F7E1),
        Color(0xFFADEEC5),
        Color(0xFF6BE3A2),
        Color(0xFF2BD17D),
        Color(0xFF12B867),
        Color(0xFF0BA45D),
        Color(0xFF079355),
        Color(0xFF05834E),
        Color(0xFF036E45),
        Color(0xFF025D3C),
        Color(0xFF014C34),
        Color(0xFF003D2C),
        Color(0xFF002E22),
        Color(0xFF002119),
        Color(0xFF000F0C),
      ]),
      SpectrumHue.indigo: SpectrumRamp([
        Color(0xFFF7F8FF),
        Color(0xFFEBEEFF),
        Color(0xFFD8DEFF),
        Color(0xFFC0C9FF),
        Color(0xFFA7B2FF),
        Color(0xFF9197FE),
        Color(0xFF8480FE),
        Color(0xFF7A6AFD),
        Color(0xFF7155FA),
        Color(0xFF6338EE),
        Color(0xFF5424DB),
        Color(0xFF4513BF),
        Color(0xFF3706A0),
        Color(0xFF2A0081),
        Color(0xFF1F0062),
        Color(0xFF110036),
      ]),
      SpectrumHue.magenta: SpectrumRamp([
        Color(0xFFFFF5F8),
        Color(0xFFFFE8F0),
        Color(0xFFFFD5E3),
        Color(0xFFFFB9D0),
        Color(0xFFFF98BB),
        Color(0xFFFF709F),
        Color(0xFFFF4885),
        Color(0xFFF02D6E),
        Color(0xFFD92361),
        Color(0xFFBA1650),
        Color(0xFFA3053E),
        Color(0xFF880033),
        Color(0xFF6F0028),
        Color(0xFF56001E),
        Color(0xFF400016),
        Color(0xFF23000C),
      ]),
      SpectrumHue.orange: SpectrumRamp([
        Color(0xFFFFF6E7),
        Color(0xFFFFECCF),
        Color(0xFFFFDA9E),
        Color(0xFFFFC15E),
        Color(0xFFFFA213),
        Color(0xFFFC7D00),
        Color(0xFFE86A00),
        Color(0xFFD45B00),
        Color(0xFFC24E00),
        Color(0xFFA73E00),
        Color(0xFF903300),
        Color(0xFF762900),
        Color(0xFF5F2000),
        Color(0xFF491800),
        Color(0xFF341200),
        Color(0xFF190800),
      ]),
      SpectrumHue.pink: SpectrumRamp([
        Color(0xFFFFF6FC),
        Color(0xFFFFE8F7),
        Color(0xFFFFD3F0),
        Color(0xFFFFB5E6),
        Color(0xFFFF94DB),
        Color(0xFFFF67CC),
        Color(0xFFF24CB8),
        Color(0xFFE434A3),
        Color(0xFFCE2A92),
        Color(0xFFB01F7B),
        Color(0xFF981668),
        Color(0xFF800C55),
        Color(0xFF690344),
        Color(0xFF530035),
        Color(0xFF3E0027),
        Color(0xFF210015),
      ]),
      SpectrumHue.purple: SpectrumRamp([
        Color(0xFFFBF7FE),
        Color(0xFFF4EBFC),
        Color(0xFFEBDAF9),
        Color(0xFFDDC1F6),
        Color(0xFFD0A7F3),
        Color(0xFFBF8AEE),
        Color(0xFFB272EB),
        Color(0xFFA65CE7),
        Color(0xFF9A47E2),
        Color(0xFF8628D9),
        Color(0xFF730DCC),
        Color(0xFF5D00B1),
        Color(0xFF4B0090),
        Color(0xFF3B006F),
        Color(0xFF2C0054),
        Color(0xFF17002D),
      ]),
      SpectrumHue.red: SpectrumRamp([
        Color(0xFFFFF6F5),
        Color(0xFFFFEBE8),
        Color(0xFFFFD6D1),
        Color(0xFFFFBCB4),
        Color(0xFFFF9D91),
        Color(0xFFFF7665),
        Color(0xFFFF513D),
        Color(0xFFF03823),
        Color(0xFFD73220),
        Color(0xFFB72818),
        Color(0xFF9C2113),
        Color(0xFF811B0E),
        Color(0xFF68150A),
        Color(0xFF501006),
        Color(0xFF3B0B04),
        Color(0xFF1D0502),
      ]),
      SpectrumHue.seafoam: SpectrumRamp([
        Color(0xFFEBFBF6),
        Color(0xFFD3F6EA),
        Color(0xFFA9EDD8),
        Color(0xFF5CE1C2),
        Color(0xFF10CFA9),
        Color(0xFF0DB595),
        Color(0xFF0BA286),
        Color(0xFF099078),
        Color(0xFF07816D),
        Color(0xFF056C5C),
        Color(0xFF035C50),
        Color(0xFF014B43),
        Color(0xFF003C36),
        Color(0xFF002E28),
        Color(0xFF00211D),
        Color(0xFF000F0E),
      ]),
      SpectrumHue.silver: SpectrumRamp([
        Color(0xFFF7F7F7),
        Color(0xFFEFEFEF),
        Color(0xFFDFDFDF),
        Color(0xFFCCCCCC),
        Color(0xFFB7B7B7),
        Color(0xFFA0A0A0),
        Color(0xFF8F8F8F),
        Color(0xFF808080),
        Color(0xFF727272),
        Color(0xFF606060),
        Color(0xFF515151),
        Color(0xFF424242),
        Color(0xFF343434),
        Color(0xFF272727),
        Color(0xFF1C1C1C),
        Color(0xFF0C0C0C),
      ]),
      SpectrumHue.turquoise: SpectrumRamp([
        Color(0xFFEEFBFB),
        Color(0xFFD1F5F5),
        Color(0xFFA9ECED),
        Color(0xFF6FDDE4),
        Color(0xFF27CAD8),
        Color(0xFF0FB1C0),
        Color(0xFF0C9EAB),
        Color(0xFF0A8D99),
        Color(0xFF087E89),
        Color(0xFF056B74),
        Color(0xFF035A62),
        Color(0xFF014A51),
        Color(0xFF003B41),
        Color(0xFF002C31),
        Color(0xFF002023),
        Color(0xFF000F11),
      ]),
      SpectrumHue.yellow: SpectrumRamp([
        Color(0xFFFFF8CC),
        Color(0xFFFFF197),
        Color(0xFFFFDE2C),
        Color(0xFFF5C700),
        Color(0xFFE6AF00),
        Color(0xFFD29500),
        Color(0xFFC18300),
        Color(0xFFAF7400),
        Color(0xFF9E6600),
        Color(0xFF865500),
        Color(0xFF724800),
        Color(0xFF5D3B00),
        Color(0xFF4B2F00),
        Color(0xFF382300),
        Color(0xFF281900),
        Color(0xFF120B00),
      ]),
    },
  );

  /// The dark look's colours.
  static const SpectrumPalette dark = SpectrumPalette(
    gray: SpectrumRamp.gray([
      Color(0xFF111111),
      Color(0xFF1B1B1B),
      Color(0xFF222222),
      Color(0xFF2C2C2C),
      Color(0xFF323232),
      Color(0xFF393939),
      Color(0xFF444444),
      Color(0xFF6D6D6D),
      Color(0xFF8A8A8A),
      Color(0xFFAFAFAF),
      Color(0xFFDBDBDB),
      Color(0xFFF2F2F2),
      Color(0xFFFFFFFF),
    ]),
    hues: {
      SpectrumHue.blue: SpectrumRamp([
        Color(0xFF0E173F),
        Color(0xFF0F1C52),
        Color(0xFF0C2175),
        Color(0xFF122D9A),
        Color(0xFF1A3AC3),
        Color(0xFF2549E5),
        Color(0xFF345BF8),
        Color(0xFF4069FD),
        Color(0xFF5681FF),
        Color(0xFF6995FE),
        Color(0xFF7CA9FC),
        Color(0xFF98C0FC),
        Color(0xFFB5D5FD),
        Color(0xFFD5E7FE),
        Color(0xFFEEF5FF),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.brown: SpectrumRamp([
        Color(0xFF231808),
        Color(0xFF2C1F0B),
        Color(0xFF3A280E),
        Color(0xFF4E3713),
        Color(0xFF62471E),
        Color(0xFF73582F),
        Color(0xFF84683D),
        Color(0xFF8F7245),
        Color(0xFFA38454),
        Color(0xFFB59362),
        Color(0xFFC7A370),
        Color(0xFFDEB982),
        Color(0xFFE8CFA9),
        Color(0xFFF2E3CE),
        Color(0xFFFAF4EC),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.celery: SpectrumRamp([
        Color(0xFF0B1F00),
        Color(0xFF0F2600),
        Color(0xFF153301),
        Color(0xFF1F4304),
        Color(0xFF295608),
        Color(0xFF32690B),
        Color(0xFF3C7A0F),
        Color(0xFF428612),
        Color(0xFF4E9A17),
        Color(0xFF58AC1C),
        Color(0xFF64BE23),
        Color(0xFF74D52E),
        Color(0xFF88EA41),
        Color(0xFFAAFB70),
        Color(0xFFDEFFC6),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.chartreuse: SpectrumRamp([
        Color(0xFF171C00),
        Color(0xFF1E2400),
        Color(0xFF272F00),
        Color(0xFF353F00),
        Color(0xFF445200),
        Color(0xFF536400),
        Color(0xFF617400),
        Color(0xFF6A7F00),
        Color(0xFF7A9300),
        Color(0xFF88A400),
        Color(0xFF97B500),
        Color(0xFFA9CB00),
        Color(0xFFBBE100),
        Color(0xFFDBF075),
        Color(0xFFF2F9CE),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.cinnamon: SpectrumRamp([
        Color(0xFF301104),
        Color(0xFF3B1505),
        Color(0xFF4F1C07),
        Color(0xFF64290F),
        Color(0xFF7A391C),
        Color(0xFF8F4A28),
        Color(0xFFA35834),
        Color(0xFFB0623B),
        Color(0xFFC07750),
        Color(0xFFCE8863),
        Color(0xFFDC9A76),
        Color(0xFFE8B395),
        Color(0xFFEFCBB7),
        Color(0xFFF6E1D6),
        Color(0xFFFCF4EF),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.cyan: SpectrumRamp([
        Color(0xFF001D27),
        Color(0xFF002431),
        Color(0xFF003041),
        Color(0xFF004058),
        Color(0xFF005271),
        Color(0xFF03638C),
        Color(0xFF0873A8),
        Color(0xFF0D7DBA),
        Color(0xFF188EDC),
        Color(0xFF269FF4),
        Color(0xFF3FB1FF),
        Color(0xFF6BC7FF),
        Color(0xFF98DBFF),
        Color(0xFFC3ECFC),
        Color(0xFFE6F8FD),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.fuchsia: SpectrumRamp([
        Color(0xFF32003D),
        Color(0xFF3D004A),
        Color(0xFF4F005F),
        Color(0xFF660978),
        Color(0xFF7F1792),
        Color(0xFF9726AA),
        Color(0xFFAD33C0),
        Color(0xFFBA3CCE),
        Color(0xFFD549EB),
        Color(0xFFE85BFD),
        Color(0xFFF07AFF),
        Color(0xFFF59FFF),
        Color(0xFFF8BFFF),
        Color(0xFFFBDBFF),
        Color(0xFFFDF1FF),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.green: SpectrumRamp([
        Color(0xFF001E17),
        Color(0xFF00261D),
        Color(0xFF003326),
        Color(0xFF004430),
        Color(0xFF02573A),
        Color(0xFF036A43),
        Color(0xFF047C4B),
        Color(0xFF068850),
        Color(0xFF099D59),
        Color(0xFF0EAF62),
        Color(0xFF18C16E),
        Color(0xFF39D786),
        Color(0xFF7EE7AC),
        Color(0xFFBDF1D0),
        Color(0xFFE5FAEC),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.indigo: SpectrumRamp([
        Color(0xFF1E005D),
        Color(0xFF23006E),
        Color(0xFF2F008C),
        Color(0xFF3E0CAE),
        Color(0xFF4F1ED1),
        Color(0xFF5F34EB),
        Color(0xFF6D4BF8),
        Color(0xFF745BFC),
        Color(0xFF8077FE),
        Color(0xFF8B8DFE),
        Color(0xFF99A1FF),
        Color(0xFFB0BAFF),
        Color(0xFFC7D0FF),
        Color(0xFFDFE4FF),
        Color(0xFFF3F4FF),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.magenta: SpectrumRamp([
        Color(0xFF3B0016),
        Color(0xFF4A001B),
        Color(0xFF5D0022),
        Color(0xFF7B002D),
        Color(0xFF98073C),
        Color(0xFFB5134C),
        Color(0xFFCF1F5C),
        Color(0xFFE02665),
        Color(0xFFFF3377),
        Color(0xFFFF6095),
        Color(0xFFFF80AB),
        Color(0xFFFFA3C2),
        Color(0xFFFFC1D6),
        Color(0xFFFFDCE8),
        Color(0xFFFFF1F6),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.orange: SpectrumRamp([
        Color(0xFF311000),
        Color(0xFF3D1500),
        Color(0xFF501B00),
        Color(0xFF6A2400),
        Color(0xFF872F00),
        Color(0xFFA23B00),
        Color(0xFFB94900),
        Color(0xFFC75200),
        Color(0xFFE06400),
        Color(0xFFF37500),
        Color(0xFFFF8900),
        Color(0xFFFFAD2D),
        Color(0xFFFFC974),
        Color(0xFFFFE1B2),
        Color(0xFFFFF3E1),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.pink: SpectrumRamp([
        Color(0xFF3A0025),
        Color(0xFF47002C),
        Color(0xFF5A0039),
        Color(0xFF73074B),
        Color(0xFF8F1261),
        Color(0xFFAB1D77),
        Color(0xFFC4278A),
        Color(0xFFD52D97),
        Color(0xFFEC43AF),
        Color(0xFFFB5AC4),
        Color(0xFFFF7AD2),
        Color(0xFFFF9FDF),
        Color(0xFFFFBFEA),
        Color(0xFFFFDBF3),
        Color(0xFFFFF1FA),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.purple: SpectrumRamp([
        Color(0xFF29004F),
        Color(0xFF320060),
        Color(0xFF40007A),
        Color(0xFF53009F),
        Color(0xFF6B06C3),
        Color(0xFF8222D7),
        Color(0xFF943EE0),
        Color(0xFF9D4EE4),
        Color(0xFFAD69E9),
        Color(0xFFBA7FED),
        Color(0xFFC595F0),
        Color(0xFFD4B0F4),
        Color(0xFFE1C9F7),
        Color(0xFFEEE0FA),
        Color(0xFFF8F3FD),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.red: SpectrumRamp([
        Color(0xFF360A03),
        Color(0xFF440D05),
        Color(0xFF571107),
        Color(0xFF73180B),
        Color(0xFF931F11),
        Color(0xFFB12617),
        Color(0xFFCD2E1D),
        Color(0xFFDF3422),
        Color(0xFFFC432E),
        Color(0xFFFF6756),
        Color(0xFFFF8678),
        Color(0xFFFFA79D),
        Color(0xFFFFC4BD),
        Color(0xFFFFDEDB),
        Color(0xFFFFF2F0),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.seafoam: SpectrumRamp([
        Color(0xFF001E1B),
        Color(0xFF002723),
        Color(0xFF00322C),
        Color(0xFF00433B),
        Color(0xFF02564B),
        Color(0xFF046959),
        Color(0xFF067A67),
        Color(0xFF088670),
        Color(0xFF0A9A80),
        Color(0xFF0CAD8E),
        Color(0xFF0EBE9C),
        Color(0xFF1DD6B0),
        Color(0xFF7AE5CB),
        Color(0xFFBAF1DE),
        Color(0xFFE5F9F3),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.silver: SpectrumRamp([
        Color(0xFF1A1A1A),
        Color(0xFF212121),
        Color(0xFF2C2C2C),
        Color(0xFF3B3B3B),
        Color(0xFF4C4C4C),
        Color(0xFF5C5C5C),
        Color(0xFF6C6C6C),
        Color(0xFF767676),
        Color(0xFF898989),
        Color(0xFF989898),
        Color(0xFFA9A9A9),
        Color(0xFFBEBEBE),
        Color(0xFFD3D3D3),
        Color(0xFFE5E5E5),
        Color(0xFFF4F4F4),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.turquoise: SpectrumRamp([
        Color(0xFF001E21),
        Color(0xFF002529),
        Color(0xFF003136),
        Color(0xFF004248),
        Color(0xFF03545C),
        Color(0xFF056770),
        Color(0xFF077883),
        Color(0xFF09838E),
        Color(0xFF0B97A4),
        Color(0xFF0DA8B6),
        Color(0xFF10BACA),
        Color(0xFF40D0DC),
        Color(0xFF80E1E7),
        Color(0xFFB7F0F0),
        Color(0xFFE4F9F9),
        Color(0xFFFFFFFF),
      ]),
      SpectrumHue.yellow: SpectrumRamp([
        Color(0xFF251700),
        Color(0xFF2F1D00),
        Color(0xFF3D2700),
        Color(0xFF533400),
        Color(0xFF6B4300),
        Color(0xFF825200),
        Color(0xFF976100),
        Color(0xFFA46A00),
        Color(0xFFBA7C00),
        Color(0xFFCB8D00),
        Color(0xFFDA9F00),
        Color(0xFFEBB700),
        Color(0xFFF9CE00),
        Color(0xFFFFE656),
        Color(0xFFFFF6C3),
        Color(0xFFFFFFFF),
      ]),
    },
  );

  /// Grey, from the page to the words on it.
  final SpectrumRamp gray;

  /// Every hue's steps.
  final Map<SpectrumHue, SpectrumRamp> hues;

  /// The steps of [hue].
  SpectrumRamp operator [](SpectrumHue hue) => hues[hue]!;

  /// These colours for someone who asks for more contrast.
  SpectrumPalette strong({required bool dark}) => SpectrumPalette(
    gray: gray,
    hues: {
      for (final hue in SpectrumHue.values) hue: this[hue].strong(dark: dark),
    },
  );

  /// Between [a] and [b].
  static SpectrumPalette lerp(SpectrumPalette a, SpectrumPalette b, double t) =>
      identical(a, b) || a == b
      ? a
      : SpectrumPalette(
          gray: SpectrumRamp.lerp(a.gray, b.gray, t),
          hues: {
            for (final hue in SpectrumHue.values)
              hue: SpectrumRamp.lerp(a[hue], b[hue], t),
          },
        );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumPalette &&
          other.gray == gray &&
          mapEquals(other.hues, hues);

  @override
  int get hashCode => Object.hash(gray, Object.hashAll(hues.values));
}
