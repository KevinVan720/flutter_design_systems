import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'style.dart';
import 'theme.dart';

Color _shift(
  Color c, {
  double light = 0,
  double saturation = 0,
  double hue = 0,
}) {
  final h = HSLColor.fromColor(c);
  return h
      .withLightness((h.lightness + light).clamp(0.0, 1.0))
      .withSaturation((h.saturation + saturation).clamp(0.0, 1.0))
      .withHue((h.hue + hue) % 360)
      .toColor();
}

/// How far [a] stands from [b], as WCAG measures it: 1 to 21.
double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// One material's colours, as a pixel artist ramps them: a [light] and a
/// [shade] either side of the [face], the darker [band] a key stands on, the
/// [edge] that outlines it and the [onFace] colour drawn on it.
///
/// ```dart
/// final berry = PixelRamp.shaded(const Color(0xFFC8287A), onFace: const Color(0xFFFFFFFF));
/// ```
///
/// {@category Colour}
@immutable
class PixelRamp with Diagnosticable {
  /// A ramp of the given colours.
  const PixelRamp({
    required this.light,
    required this.face,
    required this.shade,
    required this.band,
    required this.edge,
    required this.onFace,
  });

  /// A hue-shifted ramp from [face]: the light warms toward yellow, the shade
  /// and band cool toward blue, as pixel artists shade. [spread] widens or
  /// narrows the steps; [edge] defaults to a deep shade of the face.
  factory PixelRamp.shaded(
    Color face, {
    required Color onFace,
    Color? edge,
    double spread = 1,
  }) {
    final hue = HSLColor.fromColor(face).hue;
    double toward(double target, double most) {
      final d = ((target - hue + 540) % 360) - 180;
      return d.sign * (d.abs() < most ? d.abs() : most);
    }

    return PixelRamp(
      light: _shift(
        face,
        light: 0.16 * spread,
        saturation: -0.02,
        hue: toward(60, 10),
      ),
      face: face,
      shade: _shift(
        face,
        light: -0.09 * spread,
        saturation: 0.04,
        hue: toward(240, 8),
      ),
      band: _shift(
        face,
        light: -0.22 * spread,
        saturation: 0.02,
        hue: toward(240, 16),
      ),
      edge: edge ?? _shift(face, light: -0.42, hue: toward(240, 22)),
      onFace: onFace,
    );
  }

  /// The lit step: a bevel's top and start, a hover.
  final Color light;

  /// The material's own colour.
  final Color face;

  /// The shaded step: a bevel's bottom and end, a press.
  final Color shade;

  /// The front a key stands on, darker than the shade.
  final Color band;

  /// The outline.
  final Color edge;

  /// Words and glyphs on the face.
  final Color onFace;

  /// A copy with the given colours.
  PixelRamp copyWith({
    Color? light,
    Color? face,
    Color? shade,
    Color? band,
    Color? edge,
    Color? onFace,
  }) => PixelRamp(
    light: light ?? this.light,
    face: face ?? this.face,
    shade: shade ?? this.shade,
    band: band ?? this.band,
    edge: edge ?? this.edge,
    onFace: onFace ?? this.onFace,
  );

  /// [a] until half way, then [b]: a palette changes in one step, never
  /// through blends.
  static PixelRamp lerp(PixelRamp a, PixelRamp b, double t) => t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelRamp &&
      other.light == light &&
      other.face == face &&
      other.shade == shade &&
      other.band == band &&
      other.edge == edge &&
      other.onFace == onFace;

  @override
  int get hashCode => Object.hash(light, face, shade, band, edge, onFace);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('face', face))
      ..add(ColorProperty('shade', shade))
      ..add(ColorProperty('band', band))
      ..add(ColorProperty('edge', edge))
      ..add(ColorProperty('onFace', onFace));
  }
}

/// Pixel's palette: a ground, words in three strengths, the ink of every
/// outline, a hard shadow, the focus cursor, and a ramp for each material
/// (windows, wells, keys, the fill of the main action, the four statuses).
///
/// A palette is a set of colours, never a blend: a hover, a tint, a scrim or
/// a disabled part steps to another colour of its ramp or dithers two of
/// them.
///
/// ```dart
/// final colors = PixelColors.from(brightness: Brightness.light, fill: const Color(0xFF2F8F4E));
/// ```
///
/// {@category Colour}
@immutable
class PixelColors with Diagnosticable {
  /// A palette of the given colours.
  const PixelColors({
    required this.brightness,
    required this.background,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.edge,
    required this.shadow,
    required this.focus,
    required this.selection,
    required this.surface,
    required this.well,
    required this.key,
    required this.fill,
    required this.danger,
    required this.success,
    required this.warning,
    required this.info,
  });

  /// Pixel's palette in light mode: indigo ink on parchment, a blue fill.
  factory PixelColors.light() => PixelColors.from(
    brightness: Brightness.light,
    background: const Color(0xFFEFE6CF),
    surface: const Color(0xFFFBF6E8),
    edge: const Color(0xFF33265A),
    text: const Color(0xFF251A3E),
    textMuted: const Color(0xFF66597F),
    fill: const Color(0xFF4660E6),
    onFill: const Color(0xFFFFFFFF),
    focus: const Color(0xFFE8452C),
  );

  /// Pixel's palette in dark mode: a deep blue night, pale ink, a gold fill.
  factory PixelColors.dark() => PixelColors.from(
    brightness: Brightness.dark,
    background: const Color(0xFF0E1030),
    surface: const Color(0xFF262F78),
    edge: const Color(0xFFDFE4FF),
    text: const Color(0xFFEEF0FF),
    textMuted: const Color(0xFFB4B8E2),
    fill: const Color(0xFFFFCC3D),
    onFill: const Color(0xFF2A1405),
    focus: const Color(0xFFFFE066),
  );

  /// The old name of [PixelColors.light].
  @Deprecated(
    'Use PixelColors.light. This was deprecated after pixel_art_ui 5.2.1.',
  )
  factory PixelColors.day() = PixelColors.light;

  /// The old name of [PixelColors.dark].
  @Deprecated(
    'Use PixelColors.dark. This was deprecated after pixel_art_ui 5.2.1.',
  )
  factory PixelColors.night() = PixelColors.dark;

  /// A palette from a few colours: [fill] for the main action, and the
  /// ground, windows, ink and words when given (else Pixel's own for
  /// [brightness]). Each material's ramp is shaded from its face.
  factory PixelColors.from({
    required Brightness brightness,
    required Color fill,
    Color? onFill,
    Color? background,
    Color? surface,
    Color? edge,
    Color? text,
    Color? textMuted,
    Color? focus,
    Color? danger,
    Color? success,
    Color? warning,
    Color? info,
  }) {
    final night = brightness == Brightness.dark;
    final ground =
        background ??
        (night ? const Color(0xFF0E1030) : const Color(0xFFEFE6CF));
    final face =
        surface ?? (night ? const Color(0xFF262F78) : const Color(0xFFFBF6E8));
    final ink =
        edge ?? (night ? const Color(0xFFDFE4FF) : const Color(0xFF33265A));
    final words =
        text ?? (night ? const Color(0xFFEEF0FF) : const Color(0xFF251A3E));
    final muted = textMuted ?? Color.lerp(words, ground, night ? 0.35 : 0.42)!;
    final deep = night ? const Color(0xFF06071A) : ink;
    final onStatus = night ? const Color(0xFF0A0A14) : const Color(0xFFFFFFFF);
    // A status the app colours itself takes Pixel's words while they read on
    // it, else the palette's own ink or ground, whichever reads better.
    Color readOn(Color face, Color usual) => _contrast(usual, face) >= 4.5
        ? usual
        : _contrast(words, face) >= _contrast(ground, face)
        ? words
        : ground;
    PixelRamp status(Color c) =>
        PixelRamp.shaded(c, onFace: readOn(c, onStatus), edge: deep);
    final wellFace = night
        ? _shift(face, light: -0.07)
        : _shift(face, light: 0.03);
    final warn =
        warning ?? (night ? const Color(0xFFFF8A3D) : const Color(0xFFE59416));
    final onFillColor =
        onFill ??
        (fill.computeLuminance() > 0.4
            ? const Color(0xFF1A1206)
            : const Color(0xFFFFFFFF));
    // The fill's own tint, taken toward the ground until the words read on it.
    final tint = _shift(fill, light: night ? -0.18 : 0.28);
    var selection = ground;
    for (var step = 0; step < 10; step++) {
      final wash = Color.lerp(tint, ground, step / 10)!;
      if (_contrast(words, wash) >= 4.5) {
        selection = wash;
        break;
      }
    }
    return PixelColors(
      brightness: brightness,
      background: ground,
      text: words,
      textMuted: muted,
      textFaint: Color.lerp(muted, ground, 0.45)!,
      edge: ink,
      shadow: night
          ? const Color(0xFF03030C)
          : _shift(ground, light: -0.30, saturation: -0.1),
      focus:
          focus ?? (night ? const Color(0xFFFFE066) : const Color(0xFFE8452C)),
      selection: selection,
      surface: PixelRamp.shaded(
        face,
        onFace: words,
        edge: ink,
        spread: night ? 0.8 : 0.45,
      ),
      well: PixelRamp(
        light: _shift(wellFace, light: 0.04),
        face: wellFace,
        shade: _shift(wellFace, light: -0.04),
        band: _shift(wellFace, light: -0.10),
        edge: ink,
        onFace: words,
      ),
      key: PixelRamp.shaded(
        night
            ? _shift(face, light: 0.12, saturation: 0.05)
            : _shift(face, light: -0.06, saturation: 0.05),
        onFace: words,
        edge: ink,
        spread: 0.7,
      ),
      fill: PixelRamp.shaded(fill, onFace: onFillColor, edge: deep),
      danger: status(
        danger ?? (night ? const Color(0xFFFF7A85) : const Color(0xFFC2302C)),
      ),
      success: status(
        success ?? (night ? const Color(0xFF4CC35E) : const Color(0xFF267F3D)),
      ),
      warning: PixelRamp(
        light: _shift(warn, light: 0.14),
        face: warn,
        shade: _shift(warn, light: -0.08),
        band: _shift(warn, light: -0.2),
        edge: deep,
        onFace: readOn(warn, const Color(0xFF2A1404)),
      ),
      info: status(
        info ?? (night ? const Color(0xFF4AB0F0) : const Color(0xFF2779BC)),
      ),
    );
  }

  /// Whether the palette is a light or a dark one.
  final Brightness brightness;

  /// The ground under everything.
  final Color background;

  /// Words.
  final Color text;

  /// Secondary words: help, captions, placeholders.
  final Color textMuted;

  /// The faintest words: disabled labels.
  final Color textFaint;

  /// The ink every outline is drawn in.
  final Color edge;

  /// The hard shadow under windows, and the dither of a scrim.
  final Color shadow;

  /// The focus cursor: the corner brackets round the focused part.
  final Color focus;

  /// The wash under chosen things that are not keys: words marked in a field,
  /// a calendar's span, a wheel's band, a time field's part. The words on it
  /// are [text].
  final Color selection;

  /// Windows: cards, dialogs, menus, toasts.
  final PixelRamp surface;

  /// Sunken wells: fields, tracks, unchecked boxes.
  final PixelRamp well;

  /// Raised keys: secondary buttons, icon buttons.
  final PixelRamp key;

  /// The main action's fill: primary buttons, checks, the slider's run.
  final PixelRamp fill;

  /// Errors and loss.
  final PixelRamp danger;

  /// Success.
  final PixelRamp success;

  /// Warnings.
  final PixelRamp warning;

  /// Information.
  final PixelRamp info;

  /// Whether it is a dark palette.
  bool get isDark => brightness == Brightness.dark;

  /// Danger's words on the ground and on a key: its shade in light mode; in dark
  /// mode its face, only as much lighter as a key needs.
  Color get dangerText {
    if (!isDark) return danger.shade;
    // The reddest tone that reads on a key.
    for (var step = 0; step < 10; step++) {
      final tone = Color.lerp(danger.face, danger.light, step / 10)!;
      if (_contrast(tone, key.face) >= 4.5) return tone;
    }
    return danger.light;
  }

  /// A link's words on the ground.
  Color get linkText => isDark ? fill.face : fill.shade;

  /// A copy with the given colours.
  PixelColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? edge,
    Color? shadow,
    Color? focus,
    Color? selection,
    PixelRamp? surface,
    PixelRamp? well,
    PixelRamp? key,
    PixelRamp? fill,
    PixelRamp? danger,
    PixelRamp? success,
    PixelRamp? warning,
    PixelRamp? info,
  }) => PixelColors(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textFaint: textFaint ?? this.textFaint,
    edge: edge ?? this.edge,
    shadow: shadow ?? this.shadow,
    focus: focus ?? this.focus,
    selection: selection ?? this.selection,
    surface: surface ?? this.surface,
    well: well ?? this.well,
    key: key ?? this.key,
    fill: fill ?? this.fill,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    info: info ?? this.info,
  );

  /// [a] until half way, then [b]: palettes change in one step.
  static PixelColors lerp(PixelColors a, PixelColors b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelColors &&
      other.brightness == brightness &&
      other.background == background &&
      other.text == text &&
      other.textMuted == textMuted &&
      other.textFaint == textFaint &&
      other.edge == edge &&
      other.shadow == shadow &&
      other.focus == focus &&
      other.selection == selection &&
      other.surface == surface &&
      other.well == well &&
      other.key == key &&
      other.fill == fill &&
      other.danger == danger &&
      other.success == success &&
      other.warning == warning &&
      other.info == info;

  @override
  int get hashCode => Object.hash(
    brightness,
    background,
    text,
    textMuted,
    textFaint,
    edge,
    shadow,
    focus,
    selection,
    surface,
    well,
    key,
    fill,
    danger,
    success,
    warning,
    info,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('edge', edge))
      ..add(ColorProperty('focus', focus))
      ..add(DiagnosticsProperty<PixelRamp>('fill', fill));
  }
}

/// How much of Pixel's decoration shows. The art grid, the stepped corners
/// and the pixel type are the look itself and stay at every setting.
///
/// Each is a [PixelRelief]; for the band, the bevels and the light each on
/// their own, give the theme a [PixelRelief] ([PixelThemeData.relief]).
///
/// {@category Theme}
enum PixelEffects implements PixelRelief {
  /// Everything: keys on their bands, bevels, the light falling in windows,
  /// the windows' drop.
  full,

  /// Keys on their bands and bevels; windows flat.
  quiet,

  /// Flat faces and outlines: no bands, bevels or light.
  plain;

  @override
  int get band => this == plain ? 0 : 2;

  @override
  bool get bevels => this != plain;

  @override
  bool get light => this == full;

  @override
  int get drop => this == full ? 2 : 0;

  @override
  PixelStyle asStyle() => _reliefStyle(this);
}

/// How far Pixel's parts stand out, piece by piece: the [band] under a key,
/// the [bevels] round a face, the [light] falling in a window and the [drop]
/// under it.
///
/// On the theme it is for the whole app; in a part's style it is for that
/// part alone:
///
/// ```dart
/// PixelThemeData(relief: const PixelRelief(band: 3, light: false))
///
/// PixelCard(style: const PixelRelief(drop: 0).asStyle(), child: note)
/// ```
///
/// {@category Theme}
@immutable
abstract interface class PixelRelief {
  /// A relief of the given pieces; Pixel's own ([PixelEffects.full]) where
  /// one is left out.
  const factory PixelRelief({int band, bool bevels, bool light, int drop}) =
      _PixelRelief;

  /// How high a key stands on its front, in art pixels: 0 lies flat.
  int get band;

  /// Whether a face is lit along its top start and shaded along its bottom
  /// end.
  bool get bevels;

  /// Whether the light falls in from a window's top, in dots.
  bool get light;

  /// How far a window (a card, a menu, a dialog) stands off the page, in art
  /// pixels: 0 lies flat.
  int get drop;

  /// This relief for one part ([PixelButton.style]) or one kind of part
  /// ([PixelThemeData.buttonStyle]).
  PixelStyle asStyle();

  /// Between [a] and [b]: whole art pixels, and a bevel or a light that
  /// changes halfway.
  static PixelRelief lerp(PixelRelief a, PixelRelief b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final near = t < 0.5 ? a : b;
    return PixelRelief(
      band: (a.band + (b.band - a.band) * t).round(),
      bevels: near.bevels,
      light: near.light,
      drop: (a.drop + (b.drop - a.drop) * t).round(),
    );
  }
}

PixelStyle _reliefStyle(PixelRelief relief) =>
    PixelStyle(slots: {PixelStyleSlots.relief: WidgetStatePropertyAll(relief)});

class _PixelRelief with Diagnosticable implements PixelRelief {
  const _PixelRelief({
    this.band = 2,
    this.bevels = true,
    this.light = true,
    this.drop = 2,
  }) : assert(band >= 0),
       assert(drop >= 0);

  @override
  final int band;

  @override
  final bool bevels;

  @override
  final bool light;

  @override
  final int drop;

  @override
  PixelStyle asStyle() => _reliefStyle(this);

  @override
  bool operator ==(Object other) =>
      other is _PixelRelief &&
      other.band == band &&
      other.bevels == bevels &&
      other.light == light &&
      other.drop == drop;

  @override
  int get hashCode => Object.hash(band, bevels, light, drop);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('band', band))
      ..add(FlagProperty('bevels', value: bevels, ifFalse: 'no bevels'))
      ..add(FlagProperty('light', value: light, ifFalse: 'no light'))
      ..add(IntProperty('drop', drop));
  }
}
