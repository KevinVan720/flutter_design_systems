import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Streamline's colours: enamel surfaces, glossy plastic, the lamps behind them
/// and the text on them.
///
/// In light mode the enamel is cream and the plastic red and yellow; in dark
/// mode the enamel is navy and the plastic orange and brass. Chrome takes its
/// light and dark from what it reflects; [chrome] gives it a hue.
///
/// {@category Theme}
@immutable
class StreamlineColors with Diagnosticable {
  /// A palette with every colour given.
  const StreamlineColors({
    required this.brightness,
    required this.page,
    required this.enamel,
    required this.well,
    required this.slot,
    required this.dial,
    required this.ink,
    required this.inkSoft,
    required this.engraved,
    required this.accent,
    required this.onAccent,
    required this.neutral,
    required this.onNeutral,
    required this.stop,
    required this.stopLegend,
    required this.error,
    required this.lamp,
    required this.lampCore,
    required this.lit,
    required this.highlight,
    required this.scrim,
    required this.teal,
    required this.cream,
    required this.red,
    this.chrome,
  });

  /// Cream enamel, red and yellow plastic, a warm lamp.
  const StreamlineColors.light()
    : brightness = Brightness.light,
      page = const Color(0xFFEAE0C8),
      enamel = const Color(0xFFF5EEDD),
      well = const Color(0xFF161A20),
      slot = const Color(0xFF2B3542),
      dial = const Color(0xFFFBF7EC),
      ink = const Color(0xFF1C2630),
      inkSoft = const Color(0xFF55606B),
      engraved = const Color(0xFF222B35),
      accent = const Color(0xFFAE2529),
      onAccent = const Color(0xFFFFF4DC),
      neutral = const Color(0xFFE9D9AE),
      onNeutral = const Color(0xFF2A1E14),
      stop = const Color(0xFF2B2623),
      stopLegend = const Color(0xFFFF6B57),
      error = const Color(0xFFA8201A),
      lamp = const Color(0xFFFFB347),
      lampCore = const Color(0xFF8A4500),
      lit = const Color(0xFFFF5A47),
      highlight = const Color(0xFFFFFFFF),
      scrim = const Color(0x7A132452),
      teal = const Color(0xFF86B8AA),
      cream = const Color(0xFFF4D791),
      red = const Color(0xFFE8361C),
      chrome = null;

  /// Navy enamel, orange and brass plastic, a pale gold lamp.
  const StreamlineColors.dark()
    : brightness = Brightness.dark,
      page = const Color(0xFF19203A),
      enamel = const Color(0xFF222B47),
      well = const Color(0xFF060912),
      slot = const Color(0xFF0C1122),
      dial = const Color(0xFF10162B),
      ink = const Color(0xFFF4E6C4),
      inkSoft = const Color(0xFFAEB6CB),
      engraved = const Color(0xFFEFE2C0),
      accent = const Color(0xFFF07A12),
      onAccent = const Color(0xFF1B1A22),
      neutral = const Color(0xFFB89B68),
      onNeutral = const Color(0xFF2A1E14),
      stop = const Color(0xFF14121A),
      stopLegend = const Color(0xFFFF6B57),
      error = const Color(0xFFFF6B57),
      lamp = const Color(0xFFFFE6A6),
      lampCore = const Color(0xFFFFE6A6),
      lit = const Color(0xFFFFB25E),
      highlight = const Color(0xFFF6DFA4),
      scrim = const Color(0xC00A0D18),
      teal = const Color(0xFF86B8AA),
      cream = const Color(0xFFF4D791),
      red = const Color(0xFFE8361C),
      chrome = null;

  /// The old name of [StreamlineColors.light].
  @Deprecated(
    'Use StreamlineColors.light. This was deprecated after streamline_ui 5.1.2.',
  )
  const StreamlineColors.day() : this.light();

  /// The old name of [StreamlineColors.dark].
  @Deprecated(
    'Use StreamlineColors.dark. This was deprecated after streamline_ui 5.1.2.',
  )
  const StreamlineColors.night() : this.dark();

  /// A palette from a few colours, the rest Streamline's own for [brightness].
  /// Text on your own [accent] takes [ink] or [page], whichever reads better on
  /// it.
  factory StreamlineColors.from({
    required Brightness brightness,
    Color? accent,
    Color? enamel,
    Color? page,
    Color? ink,
  }) {
    final base = brightness == Brightness.light
        ? const StreamlineColors.light()
        : const StreamlineColors.dark();
    final a = accent ?? base.accent;
    final light = brightness == Brightness.light
        ? (page ?? base.page)
        : (ink ?? base.ink);
    final dark = brightness == Brightness.light
        ? (ink ?? base.ink)
        : (page ?? base.page);
    final onA = _contrast(a, light) >= _contrast(a, dark) ? light : dark;
    return base.copyWith(
      accent: a,
      onAccent: accent == null ? base.onAccent : onA,
      enamel: enamel,
      page: page,
      ink: ink,
    );
  }

  /// Light or dark.
  final Brightness brightness;

  /// The page.
  final Color page;

  /// The surface of cards, panels, bars and sheets.
  final Color enamel;

  /// The dark gap round a component in a recess.
  final Color well;

  /// Slots cut into a surface, as a slider's track, and dark glass.
  final Color slot;

  /// The background of a field's text.
  final Color dial;

  /// The text.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Text and icons on chrome.
  final Color engraved;

  /// What is on or chosen and the main button: red in light mode, orange in
  /// dark mode.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// Ordinary buttons and knobs.
  final Color neutral;

  /// Text and icons on [neutral].
  final Color onNeutral;

  /// A button that destroys something.
  final Color stop;

  /// The label on [stop].
  final Color stopLegend;

  /// Error text and the mark of an error.
  final Color error;

  /// The warm light round what has the keyboard focus.
  final Color lamp;

  /// The strongest part of the focus light, at the edge of the component. In
  /// light mode it is a dark amber, so that the focus can be seen on cream and
  /// chrome; in dark mode it is as bright as [lamp].
  final Color lampCore;

  /// A label lit from behind, as the I on a switch that is on.
  final Color lit;

  /// What chrome and gloss reflect of the lamp.
  final Color highlight;

  /// What darkens the page behind a dialog or sheet.
  final Color scrim;

  /// A teal for ornament and charts.
  final Color teal;

  /// A cream for ornament and charts.
  final Color cream;

  /// A red for ornament and charts.
  final Color red;

  /// The hue of the chrome, as copper or brass; the light and dark in it stay.
  /// Null is silver in light mode and a blue steel in dark mode.
  final Color? chrome;

  /// Whether this is a light palette.
  bool get isLight => brightness == Brightness.light;

  /// The old name of [isLight].
  @Deprecated('Use isLight. This was deprecated after streamline_ui 5.1.2.')
  bool get isDay => isLight;

  /// The [accent] as it shines through glass: a slider's or meter's fill, or
  /// the chosen series of a chart in a [slot]. It is the accent itself where
  /// that stands out from the slot by [litFillContrast], else a brighter one of
  /// the same hue.
  Color get litAccent => _litAccent[this] ??= _lightUp(accent, slot);

  /// The least contrast between [litAccent] and [slot], so that a fill can be
  /// told from an empty slot without its colour.
  static const double litFillContrast = 3.4;

  static final Expando<Color> _litAccent = Expando<Color>();

  /// A copy with the given colours replaced.
  StreamlineColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? enamel,
    Color? well,
    Color? slot,
    Color? dial,
    Color? ink,
    Color? inkSoft,
    Color? engraved,
    Color? accent,
    Color? onAccent,
    Color? neutral,
    Color? onNeutral,
    Color? stop,
    Color? stopLegend,
    Color? error,
    Color? lamp,
    Color? lampCore,
    Color? lit,
    Color? highlight,
    Color? scrim,
    Color? teal,
    Color? cream,
    Color? red,
    Color? chrome,
  }) => StreamlineColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    enamel: enamel ?? this.enamel,
    well: well ?? this.well,
    slot: slot ?? this.slot,
    dial: dial ?? this.dial,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    engraved: engraved ?? this.engraved,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    neutral: neutral ?? this.neutral,
    onNeutral: onNeutral ?? this.onNeutral,
    stop: stop ?? this.stop,
    stopLegend: stopLegend ?? this.stopLegend,
    error: error ?? this.error,
    lamp: lamp ?? this.lamp,
    lampCore: lampCore ?? this.lampCore,
    lit: lit ?? this.lit,
    highlight: highlight ?? this.highlight,
    scrim: scrim ?? this.scrim,
    teal: teal ?? this.teal,
    cream: cream ?? this.cream,
    red: red ?? this.red,
    chrome: chrome ?? this.chrome,
  );

  /// Between [a] and [b]; [brightness] changes half way.
  static StreamlineColors lerp(
    StreamlineColors a,
    StreamlineColors b,
    double t,
  ) {
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return StreamlineColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      page: l(a.page, b.page),
      enamel: l(a.enamel, b.enamel),
      well: l(a.well, b.well),
      slot: l(a.slot, b.slot),
      dial: l(a.dial, b.dial),
      ink: l(a.ink, b.ink),
      inkSoft: l(a.inkSoft, b.inkSoft),
      engraved: l(a.engraved, b.engraved),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      neutral: l(a.neutral, b.neutral),
      onNeutral: l(a.onNeutral, b.onNeutral),
      stop: l(a.stop, b.stop),
      stopLegend: l(a.stopLegend, b.stopLegend),
      error: l(a.error, b.error),
      lamp: l(a.lamp, b.lamp),
      lampCore: l(a.lampCore, b.lampCore),
      lit: l(a.lit, b.lit),
      highlight: l(a.highlight, b.highlight),
      scrim: l(a.scrim, b.scrim),
      teal: l(a.teal, b.teal),
      cream: l(a.cream, b.cream),
      red: l(a.red, b.red),
      // The look's own metal is no one colour to pass through.
      chrome: a.chrome == null || b.chrome == null
          ? (t < 0.5 ? a : b).chrome
          : l(a.chrome!, b.chrome!),
    );
  }

  List<Object?> get _props => [
    brightness,
    page,
    enamel,
    well,
    slot,
    dial,
    ink,
    inkSoft,
    engraved,
    accent,
    onAccent,
    neutral,
    onNeutral,
    stop,
    stopLegend,
    error,
    lamp,
    lampCore,
    lit,
    highlight,
    scrim,
    teal,
    cream,
    red,
    chrome,
  ];

  @override
  bool operator ==(Object other) =>
      other is StreamlineColors && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('page', page))
      ..add(ColorProperty('enamel', enamel))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('chrome', chrome, defaultValue: null));
  }
}

Color _lightUp(Color accent, Color slot) {
  if (_contrast(accent, slot) >= StreamlineColors.litFillContrast) {
    return accent;
  }
  final hsl = HSLColor.fromColor(accent);
  final full = hsl.withSaturation(hsl.saturation < 0.9 ? 0.9 : hsl.saturation);
  for (var l = hsl.lightness; l <= 0.95; l += 0.005) {
    final lit = full.withLightness(l).toColor();
    if (_contrast(lit, slot) >= StreamlineColors.litFillContrast) return lit;
  }
  return full.withLightness(0.95).toColor();
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}
